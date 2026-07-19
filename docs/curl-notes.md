# Curl timing notes

`bin/httpget` keeps the summary line small so a cron log stays readable. The
values are produced by curl's `--write-out` option and are printed in seconds.

## Fields

- `status`: the final HTTP status code. Redirects are followed first.
- `total`: total time for the request, including DNS and transfer.
- `connect`: time until the TCP connection to the remote host was established.
- `starttransfer`: time until the first byte of the response body arrived.
- `bytes`: downloaded body size reported by curl.

## Retry model

Transport errors are retried up to the configured count. HTTP responses such as
`404` or `503` are valid curl results, so the wrapper reports them without a
retry. This keeps scheduled checks from hiding application-level failures behind
repeated requests.

## Cron example

```cron
*/5 * * * * /opt/httpget/bin/httpget https://api.local.test/health >> /var/log/httpget.log 2>&1
```

A log line with a slow `starttransfer` but a small `connect` often points at
server processing rather than network setup.

## Limits

The helper does not parse response bodies and does not validate JSON payloads.
It also assumes that the local clock and curl build are consistent across hosts.
