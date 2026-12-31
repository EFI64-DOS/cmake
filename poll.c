// SPDX-License-Identifier: MIT
// libuv uses level-triggered registrations with a descriptor as user data.
// Its pipe implementation drains wakeups so no edge-triggered fd is needed.
#include <sys/epoll.h>
#include <fcntl.h>
#include <errno.h>
#include <poll.h>
#include <string.h>
#include <unistd.h>
#include <signal.h>
enum { LIMIT=64 };
static struct epoll_event watches[LIMIT][LIMIT];

int edos_create(int flags) {
    int fd=open("/dev/null",O_RDONLY|flags);
    if (fd<0) return -1;
    if (fd>=LIMIT) { close(fd); errno=EMFILE; return -1; }
    memset(watches[fd],0,sizeof watches[fd]);
    return fd;
}

int edos_ctl(int ep,int op,int fd,struct epoll_event *ev) {
    if ((unsigned)ep>=LIMIT || (unsigned)fd>=LIMIT) { errno=EBADF; return -1; }
    struct epoll_event *item=&watches[ep][fd];
    if (op==EPOLL_CTL_ADD && item->events) { errno=EEXIST; return -1; }
    if (op!=EPOLL_CTL_ADD && !item->events) { errno=ENOENT; return -1; }
    if (op==EPOLL_CTL_DEL) item->events=0;
    else *item=*ev;
    return 0;
}

int edos_wait(int ep,struct epoll_event *out,int max,int ms,const sigset_t *mask) {
    if ((unsigned)ep>=LIMIT || max<=0) { errno=EINVAL; return -1; }
    struct pollfd fds[LIMIT];
    int count=0;
    for (int i=0;i<LIMIT;i++) if (watches[ep][i].events)
        fds[count++]=(struct pollfd){i,(short)watches[ep][i].events,0};
    sigset_t old;
    if (mask && sigprocmask(SIG_SETMASK,mask,&old)) return -1;
    int ready=poll(fds,count,ms),saved=errno;
    if (mask) sigprocmask(SIG_SETMASK,&old,NULL);
    if (ready<=0) { errno=saved; return ready; }
    int n=0;
    for (int i=0;i<count && n<max;i++) {
        struct epoll_event *item=&watches[ep][fds[i].fd];
        if (fds[i].revents&POLLNVAL) { item->events=0; continue; }
        if (!fds[i].revents) continue;
        out[n].data=item->data;
        out[n++].events=fds[i].revents;
    }
    if (!n) { errno=EINTR; return -1; }
    return n;
}
