# curl-utils

Some handy utils from my collection to work with `curl -i` responses and setting up a text-based http client workflow with curl cli.


## Example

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

It pairs well with `justfile`

```justfile
set dotenv-load

myapi:
  #!/usr/bin/env sh
  (curl -i -XPOST "$API_BASE_URL/post" --data-binary @- \
    -H 'Content-Type: application/json' \
    | tee >(http-body jq -r .json.myprop | http-capture MY_PROP) \
    | http-body -k jq) \
  <<JSON
  {
    "myprop": "hello"
  }
  JSON

anotherapi:
  #!/usr/bin/env sh
  curl -i -XGET -G "$API_BASE_URL/get" \
    -d 'foo=bar' \
    | tee >(http-header server | http-capture SERVER) \
    | http-body -k jq;
```

Which can be run as `just myapi` or `just anotherapi`


## API

#### http-header
Parse a header value from the response in stdin. Always returns exit code 0, even if header is not found.

```sh
http-header <name>
```

#### http-body
Transform the http body from the response in stdin.

```sh
http-body cmd arg1 arg2...
```

Example:
- `http-body jq .prop1.prop2`, returns the only output of the given command applied to the body
- `http-body -k jq .prop1.prop2`, returns the output of the given command applied to the body while preserving the http headers before the updated response.



#### http-capture
Add given value in an `.env` file.

```sh
echo "whatever value" | http-capture ENV_VAR_NAME
```

The above example will append `ENV_VAR_NAME='whatever alue'` to the env file. If the key already exists in the file, it will replace the value.

By default, it will use the .env file in the current directory. To use a different .env file, you can specify `HTTP_ENVFILE` env with the path to the .env file.
