# Curl utils

Some handy utils from my collection to work with `curl -i` responses and setting up a text-based http client workflow with curl.


### Example

```sh
#!/usr/bin/env sh

source ./.env;

(curl -i -XPOST "$API_BASE_URL/post" --data-binary @- \
  -H 'Content-Type: application/json' \
  | tee >(http-header server | http-capture SERVER) \
  | tee >(http-body jq -r .json.myprop | http-capture MY_PROP) \
  | http-body -k jq) \
<<JSON
{
  "myprop": "hello"
}
JSON
```

Pairs well with `justfile`

```justfile
set dotenv-load

myapi:
  #!/usr/bin/env sh
  (curl -i -XPOST "$API_BASE_URL/post" --data-binary @- \
    -H 'Content-Type: application/json' \
    | tee >(http-header server | http-capture SERVER) \
    | tee >(http-body jq -r .json.myprop | http-capture MY_PROP) \
    | http-body -k jq) \
  <<JSON
  {
    "myprop": "hello"
  }
  JSON

anotherapi:
  #!/usr/bin/env sh
  (curl -i -XGET -G "$API_BASE_URL/get" \
    -d 'foo=bar' \
    | tee >(http-header server | http-capture SERVER) \
    | http-body -k jq) \
  <<JSON
  {
    "myprop": "hello"
  }
  JSON
```

Which can be run as `just myapi`

