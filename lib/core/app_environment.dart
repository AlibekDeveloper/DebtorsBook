/// Which Firebase project the app talks to.
enum AppEnvironment { demo, prod }

/// Maps a build flavor to its environment.
///
/// Anything except an explicit `prod` is demo, so a build without a flavor
/// can never write test data into production by accident.
AppEnvironment environmentFor(String? flavor) =>
    flavor == 'prod' ? AppEnvironment.prod : AppEnvironment.demo;
