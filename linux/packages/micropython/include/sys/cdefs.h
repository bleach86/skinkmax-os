/* The BSD <sys/cdefs.h> macros MicroPython's Berkeley DB (btree) uses,
   for the build only: musl has no sys/cdefs.h. */
#ifndef _SYS_CDEFS_H
#define _SYS_CDEFS_H
#define __P(args) args
#ifdef __cplusplus
#define __BEGIN_DECLS extern "C" {
#define __END_DECLS }
#else
#define __BEGIN_DECLS
#define __END_DECLS
#endif
#endif
