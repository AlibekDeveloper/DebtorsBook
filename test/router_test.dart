import 'package:flutter_test/flutter_test.dart';
import 'package:qarzdorlar/router.dart';

void main() {
  test('unauthenticated user goes to /login', () {
    expect(appRedirect(loggedIn: false, activeStoreId: null, location: '/'),
        '/login');
    expect(
        appRedirect(loggedIn: false, activeStoreId: null, location: '/reports'),
        '/login');
  });

  test('unauthenticated user may stay on /login and /register', () {
    expect(appRedirect(loggedIn: false, activeStoreId: null, location: '/login'),
        isNull);
    expect(
        appRedirect(
            loggedIn: false, activeStoreId: null, location: '/register'),
        isNull);
  });

  test('authenticated user without store goes to /store', () {
    expect(appRedirect(loggedIn: true, activeStoreId: null, location: '/'),
        '/store');
    expect(appRedirect(loggedIn: true, activeStoreId: null, location: '/login'),
        '/store');
    expect(appRedirect(loggedIn: true, activeStoreId: null, location: '/store'),
        isNull);
  });

  test('authenticated user with store leaves auth pages', () {
    expect(appRedirect(loggedIn: true, activeStoreId: 's1', location: '/login'),
        '/');
    expect(appRedirect(loggedIn: true, activeStoreId: 's1', location: '/'),
        isNull);
    expect(
        appRedirect(loggedIn: true, activeStoreId: 's1', location: '/store'),
        isNull);
  });
}
