# httpget-curl-notes

Small curl wrappers for scheduled checks. The entry point is `bin/httpget`, which
runs one request and prints a compact record of the HTTP status and the main
curl timing fields. The format is meant for cron logs where a full curl trace
would be too noisy.

## Behaviour

- Prints `status`, `total`, `connect`, `starttransfer`, and `bytes` on one line.
- Reads defaults from `config/httpget.json`; command flags override them.
- Supports `GET` by default and `--method` for other verbs.
- Retries transport failures up to `retries` times with a one-second pause.
- Returns exit code `2` for invalid arguments and `1` when all attempts fail.
- Leaves response bodies in a temporary file; set `HTTPGET_BODY=1` to print them.
- Follows redirects because `--location` is enabled in the curl call.

## Usage

```sh
bin/httpget https://api.local.test/health
```

Example output:

```text
status=200 total=0.184s connect=0.021s starttransfer=0.132s bytes=17
```

For a cron job:

```cron
*/5 * * * * /opt/httpget/bin/httpget https://api.local.test/health >> /var/log/httpget.log 2>&1
```

## Notes

- Timing values come from curl's `--write-out` variables, so they include DNS,
  TCP, TLS, and transfer time as reported by curl.
- The config reader handles the flat JSON used in `config/httpget.json`. Nested
  objects are out of scope for this helper.
- Network failures are retried; HTTP error statuses are reported but not retried.
- The wrapper assumes `curl` is installed and available on `PATH`.

## Tests

```sh
tests/run_tests.sh
```
