package main

/*
#include <stdlib.h>
#include <string.h>

typedef void (*status_callback)(const char* status_json);

static status_callback g_status_callback = NULL;

static inline void set_status_callback(status_callback cb) {
    g_status_callback = cb;
}

static inline void trigger_status_callback(const char* data) {
    if (g_status_callback != NULL) {
        g_status_callback(data);
    }
}
*/
import "C"
import (
	"context"
	"encoding/json"
	"unsafe"

	"tailscale.com/client/local"
	"tailscale.com/ipn"
)

var (
	lc     *local.Client
	ctx    context.Context
	cancel context.CancelFunc
	initialized bool
)

//export tailscale_init
func tailscale_init() {
	if initialized {
		return
	}
	ctx, cancel = context.WithCancel(context.Background())
	lc = &local.Client{}
	initialized = true
}

//export tailscale_cleanup
func tailscale_cleanup() {
	if cancel != nil {
		cancel()
	}
	initialized = false
}

//export tailscale_connect
func tailscale_connect() *C.char {
	if !initialized || lc == nil {
		return C.CString("not initialized")
	}
	_, err := lc.EditPrefs(ctx, &ipn.MaskedPrefs{
		Prefs: ipn.Prefs{
			WantRunning: true,
		},
		WantRunningSet: true,
	})
	if err != nil {
		return C.CString(err.Error())
	}
	return nil
}

//export tailscale_disconnect
func tailscale_disconnect() *C.char {
	if !initialized || lc == nil {
		return C.CString("not initialized")
	}
	_, err := lc.EditPrefs(ctx, &ipn.MaskedPrefs{
		Prefs: ipn.Prefs{
			WantRunning: false,
		},
		WantRunningSet: true,
	})
	if err != nil {
		return C.CString(err.Error())
	}
	return nil
}

//export tailscale_get_status
func tailscale_get_status() *C.char {
	if !initialized || lc == nil {
		return C.CString(`{"error": "not initialized"}`)
	}
	
	status, err := lc.Status(ctx)
	if err != nil {
		return C.CString(`{"error": "` + err.Error() + `"}`)
	}

	data, _ := json.Marshal(status)
	return C.CString(string(data))
}

//export tailscale_set_exit_node
func tailscale_set_exit_node(nodeID *C.char) *C.char {
	return nil
}

//export tailscale_free_string
func tailscale_free_string(s *C.char) {
	C.free(unsafe.Pointer(s))
}

//export tailscale_watch_status
func tailscale_watch_status(callback C.status_callback) {
	if !initialized || lc == nil {
		return
	}
	go func() {
		watcher, err := lc.WatchIPNBus(ctx, 0)
		if err != nil {
			return
		}
		defer watcher.Close()

		for {
			select {
			case <-ctx.Done():
				return
			default:
				n, err := watcher.Next()
				if err != nil {
					return
				}
				if n.State != nil || n.Prefs != nil {
					status, _ := lc.Status(ctx)
					data, _ := json.Marshal(status)
					cstr := C.CString(string(data))
					C.trigger_status_callback(cstr)
					C.free(unsafe.Pointer(cstr))
				}
			}
		}
	}()
}

func main() {}
