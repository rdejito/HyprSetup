#define _POSIX_C_SOURCE 200809L
#include <errno.h>
#include <math.h>
#include <poll.h>
#include <signal.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#include <wayland-client.h>

#include "hyprland-ctm-control-v1-client.h"
#include "xdg-output-unstable-v1-client.h"

#define MAX_OUTPUTS 16
#define STATE_PATH_SIZE 512

struct state;

struct output_ctx {
    struct state *state;
    struct wl_output *output;
    struct zxdg_output_v1 *xdg_output;
    uint32_t global_name;
    char make[128];
    char model[128];
};

struct state {
    struct wl_display *display;
    struct wl_registry *registry;
    struct hyprland_ctm_control_manager_v1 *ctm_manager;
    struct zxdg_output_manager_v1 *xdg_manager;

    struct output_ctx outputs[MAX_OUTPUTS];
    size_t output_count;

    struct wl_output *target_output;
    const char *target_name;
    const char *model_hint;
    char state_path[STATE_PATH_SIZE];
    char last_state[256];
    double last[3];
    bool have_last;
    bool blocked;
    bool matched;
};

static volatile sig_atomic_t keep_running = 1;

static void on_signal(int sig) {
    (void)sig;
    keep_running = 0;
}

static void clamp_factors(double v[3]) {
    for (int i = 0; i < 3; i++) {
        if (!isfinite(v[i])) {
            v[i] = 1.0;
        } else if (v[i] < 0.0) {
            v[i] = 0.0;
        } else if (v[i] > 1.0) {
            v[i] = 1.0;
        }
    }
}

static bool read_factors(struct state *s, double out[3]) {
    FILE *f = fopen(s->state_path, "r");
    if (!f) {
        out[0] = out[1] = out[2] = 0.70;
        return true;
    }

    char line[256] = {0};
    if (!fgets(line, sizeof(line), f)) {
        fclose(f);
        return false;
    }
    fclose(f);

    double a = 1.0, b = 1.0, c = 1.0;
    int n = sscanf(line, " %lf %lf %lf", &a, &b, &c);
    if (n == 1) {
        b = a;
        c = a;
    } else if (n != 3) {
        return false;
    }

    out[0] = a;
    out[1] = b;
    out[2] = c;
    clamp_factors(out);
    return true;
}

static void apply_ctm(struct state *s) {
    if (!s->ctm_manager || !s->target_output || s->blocked) {
        return;
    }

    double v[3];
    char raw[256] = {0};
    FILE *f = fopen(s->state_path, "r");
    if (f) {
        if (fgets(raw, sizeof(raw), f)) {
            /* strip trailing newline for stable comparisons */
            size_t len = strlen(raw);
            while (len > 0 && (raw[len - 1] == '\n' || raw[len - 1] == '\r')) {
                raw[--len] = '\0';
            }
        }
        fclose(f);
    }

    if (!read_factors(s, v)) {
        return;
    }

    if (s->have_last && strcmp(raw, s->last_state) == 0 &&
        fabs(v[0] - s->last[0]) < 1e-6 &&
        fabs(v[1] - s->last[1]) < 1e-6 &&
        fabs(v[2] - s->last[2]) < 1e-6) {
        return;
    }

    hyprland_ctm_control_manager_v1_set_ctm_for_output(
        s->ctm_manager,
        s->target_output,
        wl_fixed_from_double(v[0]), wl_fixed_from_double(0.0), wl_fixed_from_double(0.0),
        wl_fixed_from_double(0.0), wl_fixed_from_double(v[1]), wl_fixed_from_double(0.0),
        wl_fixed_from_double(0.0), wl_fixed_from_double(0.0), wl_fixed_from_double(v[2]));
    hyprland_ctm_control_manager_v1_commit(s->ctm_manager);
    wl_display_flush(s->display);

    snprintf(s->last_state, sizeof(s->last_state), "%s", raw);
    s->last[0] = v[0];
    s->last[1] = v[1];
    s->last[2] = v[2];
    s->have_last = true;

    fprintf(stderr, "hdmi-ctm: applied RGB factors %.3f %.3f %.3f to %s\n",
            v[0], v[1], v[2], s->target_name);
}

static void ctm_blocked(void *data, struct hyprland_ctm_control_manager_v1 *manager) {
    struct state *s = data;
    (void)manager;
    s->blocked = true;
    fprintf(stderr, "hdmi-ctm: another client owns the CTM manager; exiting\n");
}

static const struct hyprland_ctm_control_manager_v1_listener ctm_listener = {
    .blocked = ctm_blocked,
};

static void output_geometry(void *data, struct wl_output *output,
                            int32_t x, int32_t y,
                            int32_t physical_width, int32_t physical_height,
                            int32_t subpixel,
                            const char *make, const char *model,
                            int32_t transform) {
    struct output_ctx *ctx = data;
    (void)output; (void)x; (void)y; (void)physical_width; (void)physical_height;
    (void)subpixel; (void)transform;

    snprintf(ctx->make, sizeof(ctx->make), "%s", make ? make : "");
    snprintf(ctx->model, sizeof(ctx->model), "%s", model ? model : "");
    if (getenv("HDMI_CTM_DEBUG")) {
        fprintf(stderr, "hdmi-ctm debug: output geometry make='%s' model='%s'\n",
                ctx->make, ctx->model);
    }
}

static void output_mode(void *data, struct wl_output *output,
                        uint32_t flags, int32_t width, int32_t height, int32_t refresh) {
    (void)data; (void)output; (void)flags; (void)width; (void)height; (void)refresh;
}

static void output_done(void *data, struct wl_output *output) {
    (void)data; (void)output;
}

static void output_scale(void *data, struct wl_output *output, int32_t factor) {
    (void)data; (void)output; (void)factor;
}

static void output_name(void *data, struct wl_output *output, const char *name) {
    (void)data; (void)output; (void)name;
}

static void output_description(void *data, struct wl_output *output, const char *description) {
    (void)data; (void)output; (void)description;
}

static const struct wl_output_listener output_listener = {
    .geometry = output_geometry,
    .mode = output_mode,
    .done = output_done,
    .scale = output_scale,
    .name = output_name,
    .description = output_description,
};

static void xdg_logical_position(void *data, struct zxdg_output_v1 *xdg_output,
                                 int32_t x, int32_t y) {
    (void)data; (void)xdg_output; (void)x; (void)y;
}

static void xdg_logical_size(void *data, struct zxdg_output_v1 *xdg_output,
                             int32_t width, int32_t height) {
    (void)data; (void)xdg_output; (void)width; (void)height;
}

static void xdg_done(void *data, struct zxdg_output_v1 *xdg_output) {
    (void)data; (void)xdg_output;
    if (getenv("HDMI_CTM_DEBUG")) {
        fprintf(stderr, "hdmi-ctm debug: xdg done\n");
    }
}

static void xdg_name(void *data, struct zxdg_output_v1 *xdg_output, const char *name) {
    struct output_ctx *ctx = data;
    (void)xdg_output;
    if (getenv("HDMI_CTM_DEBUG")) {
        fprintf(stderr, "hdmi-ctm debug: xdg output name '%s'\n", name ? name : "(null)");
    }
    if (name && strcmp(name, ctx->state->target_name) == 0 && ctx->output) {
        ctx->state->target_output = ctx->output;
        ctx->state->matched = true;
    }
}

static void xdg_description(void *data, struct zxdg_output_v1 *xdg_output,
                            const char *description) {
    (void)data; (void)xdg_output; (void)description;
}

static const struct zxdg_output_v1_listener xdg_output_listener = {
    .logical_position = xdg_logical_position,
    .logical_size = xdg_logical_size,
    .done = xdg_done,
    .name = xdg_name,
    .description = xdg_description,
};

static void maybe_create_xdg_output(struct state *s, struct output_ctx *ctx) {
    if (!s->xdg_manager || !ctx->output || ctx->xdg_output) {
        return;
    }
    ctx->xdg_output = zxdg_output_manager_v1_get_xdg_output(s->xdg_manager, ctx->output);
    if (ctx->xdg_output) {
        zxdg_output_v1_add_listener(ctx->xdg_output, &xdg_output_listener, ctx);
    }
}

static void registry_global(void *data, struct wl_registry *registry,
                            uint32_t name, const char *interface, uint32_t version) {
    struct state *s = data;

    if (getenv("HDMI_CTM_DEBUG")) {
        fprintf(stderr, "hdmi-ctm debug: global %u %s v%u\n", name, interface ? interface : "(null)", version);
    }

    if (strcmp(interface, "hyprland_ctm_control_manager_v1") == 0) {
        uint32_t bind_version = version < 2 ? version : 2;
        s->ctm_manager = wl_registry_bind(registry, name,
                                          &hyprland_ctm_control_manager_v1_interface,
                                          bind_version);
        if (s->ctm_manager) {
            hyprland_ctm_control_manager_v1_add_listener(s->ctm_manager, &ctm_listener, s);
        }
    } else if (strcmp(interface, "zxdg_output_manager_v1") == 0) {
        uint32_t bind_version = version < 3 ? version : 3;
        s->xdg_manager = wl_registry_bind(registry, name,
                                          &zxdg_output_manager_v1_interface,
                                          bind_version);
        if (s->xdg_manager) {
            for (size_t i = 0; i < s->output_count; i++) {
                maybe_create_xdg_output(s, &s->outputs[i]);
            }
        }
    } else if (strcmp(interface, "wl_output") == 0 && s->output_count < MAX_OUTPUTS) {
        struct output_ctx *ctx = &s->outputs[s->output_count++];
        memset(ctx, 0, sizeof(*ctx));
        ctx->state = s;
        ctx->global_name = name;
        ctx->output = wl_registry_bind(registry, name, &wl_output_interface, 1);
        if (ctx->output) {
            wl_output_add_listener(ctx->output, &output_listener, ctx);
            maybe_create_xdg_output(s, ctx);
        }
    }
}

static void registry_global_remove(void *data, struct wl_registry *registry, uint32_t name) {
    struct state *s = data;
    (void)registry;
    for (size_t i = 0; i < s->output_count; i++) {
        if (s->outputs[i].global_name == name) {
            if (s->target_output == s->outputs[i].output) {
                s->target_output = NULL;
                s->matched = false;
            }
            s->outputs[i].output = NULL;
            break;
        }
    }
}

static const struct wl_registry_listener registry_listener = {
    .global = registry_global,
    .global_remove = registry_global_remove,
};

static void resolve_target_by_model(struct state *s) {
    if (s->matched || !s->model_hint) {
        return;
    }
    for (size_t i = 0; i < s->output_count; i++) {
        struct output_ctx *ctx = &s->outputs[i];
        if (ctx->output && ctx->model[0] && strstr(ctx->model, s->model_hint)) {
            s->target_output = ctx->output;
            s->matched = true;
            fprintf(stderr, "hdmi-ctm: matched fallback model '%s'\n", ctx->model);
            return;
        }
    }
}

int main(int argc, char **argv) {
    struct state s;
    memset(&s, 0, sizeof(s));

    s.target_name = argc > 1 ? argv[1] : "HDMI-A-1";
    s.model_hint = getenv("HDMI_CTM_MODEL") ? getenv("HDMI_CTM_MODEL") : "N2255GP";

    const char *runtime = getenv("XDG_RUNTIME_DIR");
    snprintf(s.state_path, sizeof(s.state_path), "%s/hdmi-ctm-factors",
             runtime && runtime[0] ? runtime : "/tmp");

    signal(SIGINT, on_signal);
    signal(SIGTERM, on_signal);
    signal(SIGHUP, on_signal);

    s.display = wl_display_connect(NULL);
    if (!s.display) {
        fprintf(stderr, "hdmi-ctm: cannot connect to Wayland display\n");
        return 1;
    }

    s.registry = wl_display_get_registry(s.display);
    if (!s.registry || wl_registry_add_listener(s.registry, &registry_listener, &s) < 0) {
        fprintf(stderr, "hdmi-ctm: cannot get Wayland registry\n");
        return 1;
    }

    if (wl_display_roundtrip(s.display) < 0 || wl_display_get_error(s.display)) {
        fprintf(stderr, "hdmi-ctm: registry roundtrip failed\n");
        return 1;
    }
    /* Bindings created in the first roundtrip need one more roundtrip to
       deliver wl_output/xdg_output properties. */
    if (wl_display_roundtrip(s.display) < 0 || wl_display_get_error(s.display)) {
        fprintf(stderr, "hdmi-ctm: output roundtrip failed\n");
        return 1;
    }

    resolve_target_by_model(&s);

    if (!s.ctm_manager) {
        fprintf(stderr, "hdmi-ctm: Hyprland CTM control protocol is unavailable\n");
        return 1;
    }
    if (!s.target_output) {
        fprintf(stderr, "hdmi-ctm: output '%s' was not found\n", s.target_name);
        return 1;
    }

    apply_ctm(&s);
    if (s.blocked) {
        return 1;
    }

    while (keep_running) {
        wl_display_dispatch_pending(s.display);
        wl_display_flush(s.display);

        struct pollfd pfd = {
            .fd = wl_display_get_fd(s.display),
            .events = POLLIN,
        };
        int ret = poll(&pfd, 1, 1000);
        if (ret < 0) {
            if (errno == EINTR) {
                continue;
            }
            fprintf(stderr, "hdmi-ctm: poll failed: %s\n", strerror(errno));
            break;
        }
        if (ret > 0 && (pfd.revents & POLLIN)) {
            if (wl_display_dispatch(s.display) < 0) {
                fprintf(stderr, "hdmi-ctm: Wayland dispatch failed\n");
                break;
            }
        }
        if (wl_display_get_error(s.display)) {
            fprintf(stderr, "hdmi-ctm: Wayland display error\n");
            break;
        }

        apply_ctm(&s);
        if (s.blocked) {
            break;
        }
    }

    return 0;
}
