# TagDataTranslation for .NET for Android

A wrapper around the library for apps that are built with .NET for Android. Those apps can also use the [NuGet package](https://www.nuget.org/packages/TagDataTranslation) directly, which is simpler.

This project does not work in Kotlin or Java apps, because they have no .NET runtime. The package for those apps is in [`sdk/kotlin`](../kotlin/README.md).

## Building

```bash
dotnet build sdk/android/TagDataTranslation.Android.csproj
```

## License

Business Source License 1.1. Production use requires a commercial license -- contact tdt@mimasu.nl.
