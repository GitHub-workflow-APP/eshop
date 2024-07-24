# Packaging Notes for eshop

## Docker

### Build

```bash
docker build --file .veracode/Dockerfile --tag pkgtest-dotnet .
```

### Packaging

To run the manual packaging script run:

```bash
docker run --rm -v "$(pwd):/app" --entrypoint .veracode/manual-package.sh -w /app pkgtest-dotnet
```

To run the auto-package script run:

```bash
docker run --rm -v "$(pwd):/app" --entrypoint .veracode/auto-package.sh -w /app pkgtest-dotnet
```

To get an interactive shell with the project loaded (useful for debugging) run:

```bash
docker run --rm -it -v "$(pwd):/app" --entrypoint bash -w /app pkgtest-dotnet
```

## Packaging Prerequisites

In addition to installing the latest .NET SDK, when running on MacOS or Linux from the command-line, the Aspire workload needs to be installed with the following commands:

```shell
dotnet workload update
dotnet workload install aspire
dotnet workload install maui-tizen
dotnet workload install android
dotnet workload install ios
dotnet workload install maccatalyst
dotnet restore eShop.Web.slnf
```

Note that it is NOT expected that the packager will be able to automatically prepare the environment with these prerequisites.

## Project Table

The following lists all of the `.csproj` files contained within this project and whether they need to be included in the output of packaging.

### Key

- &#10003;: Project is a top-level project that represents a deployable artifact of the application.
- &#10007;: Project is referenced by another project or represents an arifact of an unsupported type.

| Project Path                                                   | Include? |
|----------------------------------------------------------------|----------|
| tests/Ordering.UnitTests/Ordering.UnitTests.csproj             | &#10007; |
| tests/Catalog.FunctionalTests/Catalog.FunctionalTests.csproj   | &#10007; |
| tests/Ordering.FunctionalTests/Ordering.FunctionalTests.csproj | &#10007; |
| tests/ClientApp.UnitTests/ClientApp.UnitTests.csproj           | &#10007; |
| tests/Basket.UnitTests/Basket.UnitTests.csproj                 | &#10007; |
| src/IntegrationEventLogEF/IntegrationEventLogEF.csproj         | &#10007; |
| src/HybridApp/HybridApp.csproj                                 | &#10007; |
| src/ClientApp/ClientApp.csproj                                 | &#10007; |
| src/WebAppComponents/WebAppComponents.csproj                   | &#10007; |
| src/EventBus/EventBus.csproj                                   | &#10007; |
| src/Basket.API/Basket.API.csproj                               | &#10003; |
| src/eShop.AppHost/eShop.AppHost.csproj                         | &#10007; |
| src/WebApp/WebApp.csproj                                       | &#10003; |
| src/Ordering.API/Ordering.API.csproj                           | &#10003; |
| src/Ordering.Infrastructure/Ordering.Infrastructure.csproj     | &#10007; |
| src/PaymentProcessor/PaymentProcessor.csproj                   | &#10003; |
| src/Identity.API/Identity.API.csproj                           | &#10003; |
| src/Mobile.Bff.Shopping/Mobile.Bff.Shopping.csproj             | &#10003; |
| src/EventBusRabbitMQ/EventBusRabbitMQ.csproj                   | &#10007; |
| src/WebhookClient/WebhookClient.csproj                         | &#10003; |
| src/eShop.ServiceDefaults/eShop.ServiceDefaults.csproj         | &#10007; |
| src/OrderProcessor/OrderProcessor.csproj                       | &#10007; |
| src/Ordering.Domain/Ordering.Domain.csproj                     | &#10007; |
| src/Catalog.API/Catalog.API.csproj                             | &#10003; |
| src/Webhooks.API/Webhooks.API.csproj                           | &#10003; |

## Current Issues

Manual packaging fails with the following error when publishing project `src/WebApp/WebApp.csproj`:

```bash
/Users/rlayzell/dev/static/packager/static-packager-repos/dotnet/eShop/src/WebApp/publish/wwwroot/Components/Chatbot/Chatbot.razor.js : error BLAZOR106: The JS module file '/Users/rlayzell/dev/static/packager/static-packager-repos/dotnet/eShop/src/WebApp/publish/wwwroot/Components/Chatbot/Chatbot.razor.js' was defined but no associated razor component or view was found for it. [/Users/rlayzell/dev/static/packager/static-packager-repos/dotnet/eShop/src/WebApp/WebApp.csproj]
```