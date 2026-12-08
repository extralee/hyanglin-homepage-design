# SQL Injection WAF — 2026-09-23
if ($query_string ~* "(union.+(all.+)?select|insert.+into|delete.+from|drop.+(table|database)|update.+set|;.+exec|'.+--|(or|and).+1.?=.?1)") {
    return 403;
}
