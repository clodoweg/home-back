/** RLS des migrations — chaque table du schéma Prisma active la Row Level Security (Supabase expose `public` via PostgREST). */
import { readdirSync, readFileSync } from 'node:fs';
import path from 'node:path';
import { describe, expect, it } from 'vitest';

const prismaDir = path.join(process.cwd(), 'prisma');
const migrationsDir = path.join(prismaDir, 'migrations');

function readAllMigrations(): string {
    return readdirSync(migrationsDir, { withFileTypes: true })
        .filter((entry) => entry.isDirectory())
        .map((entry) => readFileSync(path.join(migrationsDir, entry.name, 'migration.sql'), 'utf8'))
        .join('\n');
}

function listSchemaTables(): string[] {
    const schema = readFileSync(path.join(prismaDir, 'schema.prisma'), 'utf8');
    return [...schema.matchAll(/^model\s+(\w+)\s*\{([^}]*)\}/gm)].map(([, model, body]) => {
        const mappedName = /@@map\("([^"]+)"\)/.exec(body)?.[1];
        return mappedName ?? model;
    });
}

describe('migrations: Row Level Security', () => {
    it('active la RLS sur chaque table du schéma', () => {
        const migrations = readAllMigrations();
        const tables = listSchemaTables();
        expect(tables.length).toBeGreaterThan(0);

        const tablesWithoutRls = tables.filter(
            (table) => !new RegExp(`ALTER TABLE "${table}" ENABLE ROW LEVEL SECURITY`).test(migrations),
        );
        expect(tablesWithoutRls).toEqual([]);
    });
});
