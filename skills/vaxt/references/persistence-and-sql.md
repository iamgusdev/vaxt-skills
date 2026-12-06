# Persistence, MyBatis XML, and Concurrency

## DDL-first and script placement

- Require exact `CREATE TABLE ...` DDL before writing SQL, MyBatis `@Mapper`, entity, or repository code. Stop and ask if DDL is missing.
- Keep SQL schema and seed scripts outside `src/main/resources/` (for example under `sql/`).

## MyBatis XML and SQL hygiene

- Place all SQL statements in co-located `*Mapper.xml` files in the same package as `*Mapper.java`. `pom.xml` copies `src/main/java/**/*.xml`, `mybatis.mapper-locations` scans `classpath*:com/valcub/**/*.xml`, and `@MapperScan` covers `com.valcub.modules` and `com.valcub.integrations.persistence`.
- Complex read-only list projections may project read DTOs directly via co-located `*Mapper.xml` under `queries/`.
- Escape user-supplied `LIKE` filters with `SqlLikeUtils.escape(q)` and `ESCAPE '!'`.
- Batch multi-row writes with `<foreach>` inserts or `CASE WHEN` updates.
- Pass `Instant` timestamps from `ClockProvider.now()`.
- Use `PageQuery` (`offset()`, `size()`) with SQL `LIMIT/OFFSET` and `PageResult.map(...)` for paginated queries.

## Integrity and optimistic concurrency

- Catch `DuplicateKeyException` on unique-key writes and map it to a `DomainError`.
- Assert affected row counts (`== 1` or `> 0`) on `update`/`delete` before mutating child tables or publishing events, respecting foreign-key order (for example upserting `sys_permission` before inserting or updating `sys_menu`).
- Use `AccessRevisionPort.lockRevision()` / `verifyAndBumpRevision()` for tree or access-control mutations, `VersionedAggregate` when tables carry a `version` column, or per-row `revision` checks plus UUID version locks for catalog/tree writes.
