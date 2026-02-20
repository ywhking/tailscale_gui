#include <stdlib.h>
#include <stdbool.h>

#ifndef TAILSCALE_BRIDGE_H
#define TAILSCALE_BRIDGE_H

#ifdef __cplusplus
extern "C" {
#endif

void tailscale_init(void);
void tailscale_cleanup(void);
char* tailscale_connect(void);
char* tailscale_disconnect(void);
char* tailscale_get_status(void);
char* tailscale_set_exit_node(const char* node_id);
void tailscale_free_string(char* s);

typedef void (*status_callback)(const char* status_json);
void tailscale_watch_status(status_callback callback);

#ifdef __cplusplus
}
#endif

#endif
