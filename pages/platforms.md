---
title: Платформы
---

Форм-фактор из тега чейнджсета `editor:mode` (desktop / tablet / mobile; «+» — переключались в одной сессии). Тег пишется с конца ноября 2026, более ранние правки — «Не указан».

```sql by_platform
select platform, count(distinct uid) as users, count(*) as changesets, sum(edits) as edits
from osm.changesets group by platform order by changesets desc
```

<DataTable data={by_platform}/>

<BarChart data={by_platform} x=platform y=users title="Пользователи"/>

```sql weekly
select date_trunc('week', day) as week, platform, count(*) as changesets, count(distinct uid) as users
from osm.changesets where day >= date '2026-11-23' and platform <> 'Не указан'
group by all order by week
```

<BarChart data={weekly} x=week y=changesets series=platform title="Чейнджсеты по неделям" emptySet=pass emptyMessage="Пока нет чейнджсетов с тегом editor:mode"/>
<BarChart data={weekly} x=week y=users series=platform title="Пользователи по неделям" emptySet=pass emptyMessage="Пока нет чейнджсетов с тегом editor:mode"/>

```sql by_kind
select platform, kind, count(*) as changesets
from osm.changesets where platform <> 'Не указан' group by all
```

<BarChart data={by_kind} x=platform y=changesets series=kind title="3D / Indoor по платформам" emptySet=pass emptyMessage="Пока нет чейнджсетов с тегом editor:mode"/>

```sql recent
select created_at, "user", platform, kind, edits, comment,
  'https://www.openstreetmap.org/changeset/' || id as link
from osm.changesets where platform not in ('Не указан', 'JOSM') order by created_at desc limit 50
```

<DataTable data={recent} search=true emptySet=pass emptyMessage="Пока нет чейнджсетов с тегом editor:mode">
  <Column id=created_at/><Column id=user/><Column id=platform/><Column id=kind/><Column id=edits/><Column id=comment/>
  <Column id=link contentType=link linkLabel="OSM"/>
</DataTable>
