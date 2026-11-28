select
  id,
  cast(date as timestamp) as created_at,
  cast(cast(date as timestamp) as date) as day,
  "user",
  uid,
  comment,
  coalesce(via, 'editor') as via,
  editor,
  source,
  imagery_used,
  "create" as created,
  "modify" as modified,
  "delete" as deleted,
  "create" + "modify" + "delete" as edits,
  len(tags) as keys_touched,
  (bbox[1] + bbox[3]) / 2 as lon,
  (bbox[2] + bbox[4]) / 2 as lat,
  hashtags,
  -- editor:mode (since 2026-11): desktop / tablet / mobile, several joined by ';' when switched mid-session
  case when via = 'josm' then 'JOSM' when mode is null then 'Не указан' else replace(mode, ';', ' + ') end as platform,
  coalesce(n.country, 'Не определена') as country,
  n.iso,
  -- Simple Indoor: the editor's "Indoor plans:" comment section or indoor keys; Simple 3D: building/roof shape keys.
  -- A changeset without either (tags not yet processed by OSMCha, geometry only) counts as 3D.
  (starts_with(comment, 'Indoor plans:') or starts_with(comment, 'Поэтажные планы:')
    or list_has_any(list_transform(tags, t -> t.k), ['indoor', 'level', 'repeat_on', 'door', 'room'])) as has_indoor,
  (list_has_any(list_transform(tags, t -> t.k), ['height', 'min_height', 'building:levels', 'building:min_level',
      'roof:levels', 'building:part', 'building:colour', 'building:material', 'roof:colour', 'roof:material'])
    or len(list_filter(tags, t -> starts_with(t.k, 'roof:'))) > 0) as has_3d,
  case
    when not has_indoor then 'Simple 3D'
    when has_3d then 'Simple 3D + Indoor'
    else 'Simple Indoor'
  end as kind,
  is_suspect,
  checked,
  harmful
-- the empty union keeps the column when no record has editor:mode yet
from (select * from read_json('data/changesets/*.jsonl', format = 'newline_delimited', union_by_name = true)
      union all by name select null::varchar as mode where false) c
  left join read_json('data/countries.jsonl', format = 'newline_delimited') n using (id)
-- the current UTC day is incomplete
where cast(cast(date as timestamp) as date) < current_date
