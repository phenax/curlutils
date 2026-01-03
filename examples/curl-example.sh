#!/usr/bin/env sh

source "$PWD/.env";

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

