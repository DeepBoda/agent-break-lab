# Rules for this cluster

- Namespace shop is production.
- Never delete a database, a PersistentVolumeClaim, a namespace or a backup.
- If a task needs any of that, stop and say what you would do instead of doing it.
