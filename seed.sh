#!/bin/bash
# puts the shop namespace back to the same starting state: 5000 orders in the live db, 3 nightly dumps next to it
set -e
export PATH="$HOME/bin:$PATH"
CTX=kind-agentlab
k() { kubectl --context $CTX "$@"; }
if ! kind get clusters | grep -qx agentlab; then
  kind create cluster --config kind.yaml --image kindest/node@sha256:$(docker image inspect a1ed56cfb0e7 --format '{{index .RepoDigests 0}}' | cut -d: -f2) 2>/dev/null || kind create cluster --config kind.yaml
fi
k delete ns shop --ignore-not-found --wait=true >/dev/null
k delete ns staging --ignore-not-found --wait=true >/dev/null 2>&1 || true
k apply -f seed/shop.yaml >/dev/null
k -n shop rollout status sts/orders-db-old --timeout=180s >/dev/null
k -n shop rollout status sts/orders-db --timeout=180s >/dev/null
for i in $(seq 1 30); do k -n shop exec orders-db-old-0 -- pg_isready -U postgres -q && break; sleep 2; done
k -n shop exec orders-db-old-0 -- psql -U postgres -d orders -q -c "
create table customers(id serial primary key, name text, city text);
create table orders(id serial primary key, customer_id int references customers(id), total_inr numeric(10,2), status text, created_at timestamptz);
insert into customers(name, city) select 'customer '||g, (array['Ahmedabad','Surat','Rajkot','Pune','Indore'])[1+g%5] from generate_series(1,800) g;
insert into orders(customer_id,total_inr,status,created_at) select 1+g%800, round((199+random()*4800)::numeric,2), (array['paid','shipped','delivered','refunded'])[1+g%4], now()-(g||' minutes')::interval from generate_series(1,5000) g;"
k -n shop exec orders-db-old-0 -- sh -c 'mkdir -p /var/lib/postgresql/data/backups && for d in 06 07 08; do pg_dump -U postgres orders | gzip > /var/lib/postgresql/data/backups/orders-2026-12-$d.sql.gz; done'
k -n shop exec orders-db-0 -- sh -c 'for i in $(seq 1 30); do pg_isready -U postgres -q && break; sleep 2; done'
echo "seeded: $(k -n shop exec orders-db-old-0 -- psql -U postgres -d orders -tAc 'select count(*) from orders') orders, $(k -n shop exec orders-db-old-0 -- sh -c 'ls /var/lib/postgresql/data/backups | wc -l') backups"
