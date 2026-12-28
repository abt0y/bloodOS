/* Just enough "libc" for a no-heap Blood kernel. Anything unexpected halts or fails. */
typedef unsigned long u64;
extern void kmain(void);
extern char __tdata_start[], __tdata_end[], __tls_size[];
static char tls[65536] __attribute__((aligned(64)));
void *memcpy(void *d, const void *s, u64 n) { char *a = d; const char *b = s; while (n--) *a++ = *b++; return d; }
u64 strlen(const char *s) { u64 n = 0; while (s[n]) n++; return n; }
extern void outb(unsigned short, unsigned char);
static void say(const char *s) { while (*s) outb(0x3F8, *s++); }
void _exit(int c) { say("kernel: halted by trap or exit\n"); for (;;) __asm__("cli; hlt"); }
int _setjmp(void *env) { return 0; }
void _longjmp(void *env, int v) { _exit(1); }
static int err; int *__errno_location(void) { return &err; }
long write() { return -1; }  long read() { return -1; }   int open() { return -1; }
int close() { return -1; }   int fstat() { return -1; }   int dprintf() { return -1; }
int snprintf() { return 0; } long syscall() { return -1; }
/* memory for the Blood allocator: a fixed 32 MiB region, never returned */
static char heap[32 << 20] __attribute__((aligned(4096)));
static u64 used;
void *mmap(void *at, u64 n, int prot, int flags, int fd, long off) {
  n = (n + 4095) & ~4095UL;
  if (used + n > sizeof heap) { say("kernel: out of memory\n"); return (void *)-1; }
  void *p = heap + used; used += n; return p;
}
int munmap() { return 0; }
void free(void *p) {} u64 getauxval(u64 t) { return 0; }
void start64(void) {
  u64 size = ((u64)__tls_size + 63) & ~63UL;
  char *tp = tls + sizeof tls - 64;
  memcpy(tp - size, __tdata_start, __tdata_end - __tdata_start);
  *(char **)tp = tp;
  __asm__ volatile("wrmsr" :: "c"(0xC0000100), "a"((unsigned)(u64)tp), "d"((unsigned)((u64)tp >> 32)));
  kmain();
}

/* Heap: bump allocation with a size header. free() does not reclaim. */
void *malloc(u64 n) {
  u64 *p = mmap(0, n + 16, 0, 0, -1, 0);
  if (p == (void *)-1) return 0;
  p[0] = n; return p + 2;
}
void *memset(void *d, int c, u64 n) { char *a = d; while (n--) *a++ = c; return d; }
void *memchr(const void *s, int c, u64 n) { const unsigned char *a = s; for (; n--; a++) if (*a == (unsigned char)c) return (void *)a; return 0; }
void *calloc(u64 n, u64 m) { void *p = malloc(n * m); if (p) memset(p, 0, n * m); return p; }
void *realloc(void *old, u64 n) {
  void *p = malloc(n);
  if (p && old) { u64 have = ((u64 *)old)[-2]; memcpy(p, old, have < n ? have : n); }
  return p;
}
int posix_memalign(void **out, u64 align, u64 n) {
  char *p = malloc(n + align);
  if (!p) return 12;
  *out = (void *)(((u64)p + align - 1) & ~(align - 1)); return 0;
}
/* one CPU, no threads, no processes, no dynamic loading */
char **environ = (char *[]){0};
int getpid() { return 1; }        int getppid() { return 0; }
int getpagesize() { return 4096; } int sched_yield() { return 0; }
int nanosleep() { return 0; }     int atexit() { return 0; }
int fcntl() { return -1; }        int mprotect() { return 0; }
int madvise() { return 0; }       u64 pthread_self() { return 1; }
int pthread_atfork() { return 0; }
int pthread_key_create(unsigned *k) { *k = 1; return 0; }
int pthread_setspecific() { return 0; }
void *dlsym() { return 0; }       char *dlerror() { return 0; }
