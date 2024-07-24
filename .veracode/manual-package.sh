#!/bin/bash
set -e

pushd $(dirname "$0")
repo_root=`git rev-parse --show-toplevel`
output_dir="$repo_root/.veracode/output/manual"

publishProject() {
    proj_path="$1"
    proj_dir="$(dirname "$proj_path")"
    proj_name="$(basename "$proj_path" .csproj)"
    publish_dir="$output_dir/$proj_name"
    zip_file="$proj_name.zip"
    
    # Run dotnet publish command
    dotnet publish -c Debug \
                    -p:UseAppHost=false \
                    -p:SatelliteResourceLanguages='en' \
                    -o "$publish_dir" \
                    "$repo_root/$proj_path"
    
    pushd $output_dir
    # Archive .NET assemblies.
    # Note the client solution has a runtimes folder we want to omit.
    # tar -czf "$zip_file" --exclude='*/runtimes/*' --exclude='*/Microsoft.*' --exclude='*/wwroot/*' "$proj_name"
    zip -r "$zip_file" "$proj_name" -x '*/runtimes/*' '*/Microsoft.*' '*/wwroot/*'

    # Archive any non-minified JavaScript.
    if [ -d "$publish_dir/wwwroot" ]; then
        echo Zipping wwwroot...
        # tar -czf "$proj_name-js.zip" --exclude='*.min.*' -C "$publish_dir/wwwroot" .
        cd "$publish_dir/wwwroot" && zip -r "$proj_name-js.zip" . -x '*.min.*'
        mv "$proj_name-js.zip" $output_dir
    fi
    popd
}

# From the README.md
pushd $repo_root
dotnet restore eShop.Web.slnf
popd

publishProject src/Basket.API/Basket.API.csproj
publishProject src/Catalog.API/Catalog.API.csproj
publishProject src/Identity.API/Identity.API.csproj
publishProject src/Mobile.Bff.Shopping/Mobile.Bff.Shopping.csproj
publishProject src/Ordering.API/Ordering.API.csproj
publishProject src/PaymentProcessor/PaymentProcessor.csproj
publishProject src/WebApp/WebApp.csproj # Fails to publish this project. See `PACKAGE-NOTES.md` for details.
publishProject src/WebhookClient/WebhookClient.csproj
publishProject src/Webhooks.API/Webhooks.API.csproj

popd
