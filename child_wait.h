// SPDX-License-Identifier: MIT
// EFI64-DOS implements waitpid but does not wake the loop with SIGCHLD.
#include "uv.h"
#include "internal.h"
#include "queue.h"
static void edos_io_poll(uv_loop_t *loop, int timeout) {
    if (!uv__queue_empty(&loop->process_handles) && (timeout < 0 || timeout > 20))
        timeout = 20;
    uv__io_poll(loop, timeout);
    if (!uv__queue_empty(&loop->process_handles))
        uv__wait_children(loop);
}
#define uv__io_poll edos_io_poll
