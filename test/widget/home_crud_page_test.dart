import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:perpustakaan_mini/models/book_model.dart';
import 'package:perpustakaan_mini/providers/book_provider.dart';
import 'package:perpustakaan_mini/services/firestore_service.dart';
import 'package:perpustakaan_mini/views/home_crud_page.dart';

void main() {
  testWidgets('scrolls filter actions and expands book details on icon tap', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final provider = _loadedBookProvider()
      ..books = [
        const BookModel(
          id: 'kucing',
          title: 'Kucing',
          author: 'Penulis Kucing',
          status: 'Tersedia',
          borrower: '',
        ),
      ];
    addTearDown(provider.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<BookProvider>.value(
        value: provider,
        child: const MaterialApp(home: HomeCrudPage()),
      ),
    );

    final filterScroll = find.byKey(const ValueKey('home-filter-scroll'));
    expect(
      tester.widget<SingleChildScrollView>(filterScroll).scrollDirection,
      Axis.horizontal,
    );
    expect(
      tester.getRect(find.text('Cek Baterai')).right,
      greaterThan(tester.getRect(filterScroll).right),
    );
    await tester.drag(filterScroll, const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('Cek Baterai')).right,
      lessThanOrEqualTo(tester.getRect(filterScroll).right),
    );

    expect(find.textContaining('Penulis: Penulis Kucing'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('book-icon-kucing')));
    await tester.pumpAndSettle();
    final iconContainer = tester.widget<AnimatedContainer>(
      find.byKey(const ValueKey('book-icon-container-kucing')),
    );
    expect(iconContainer.constraints?.maxWidth, 64);
    expect(iconContainer.constraints?.maxHeight, 64);
    expect(iconContainer.duration, const Duration(milliseconds: 350));
    expect(iconContainer.curve, Curves.easeOutBack);
    expect(find.textContaining('Penulis: Penulis Kucing'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('book-icon-kucing')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Penulis: Penulis Kucing'), findsNothing);
  });

  testWidgets('shows battery percentage returned by the native channel', (
    tester,
  ) async {
    const nativeChannel = MethodChannel(
      'com.nim2411500034.perpustakaan_mini/native',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(nativeChannel, (call) async {
          expect(call.method, 'getBatteryLevel');
          return 76;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(nativeChannel, null),
    );

    final provider = _loadedBookProvider();
    addTearDown(provider.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<BookProvider>.value(
        value: provider,
        child: const MaterialApp(home: HomeCrudPage()),
      ),
    );

    await tester.tap(find.widgetWithText(OutlinedButton, 'Cek Baterai'));
    await tester.pumpAndSettle();

    expect(find.text('Baterai: 76%'), findsOneWidget);
  });

  testWidgets('shows a safe error notification when battery lookup fails', (
    tester,
  ) async {
    const nativeChannel = MethodChannel(
      'com.nim2411500034.perpustakaan_mini/native',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          nativeChannel,
          (_) async => throw PlatformException(
            code: 'BATTERY_UNAVAILABLE',
            message: 'Battery information is unavailable.',
          ),
        );
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(nativeChannel, null),
    );

    final provider = _loadedBookProvider();
    addTearDown(provider.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<BookProvider>.value(
        value: provider,
        child: const MaterialApp(home: HomeCrudPage()),
      ),
    );

    await tester.tap(find.widgetWithText(OutlinedButton, 'Cek Baterai'));
    await tester.pumpAndSettle();

    expect(
      find.text('Gagal memeriksa baterai: Battery information is unavailable.'),
      findsOneWidget,
    );
  });

  testWidgets('filters books by status and shows an empty-filter message', (
    tester,
  ) async {
    final provider = BookProvider(
      firestoreService: _FakeFirestoreService(),
      firebaseAuth: _FakeFirebaseAuth(),
    );
    provider.books = [
      const BookModel(
        id: 'book-1',
        title: 'Available book',
        author: 'Author',
        status: 'Tersedia',
        borrower: '',
      ),
    ];
    provider.state = BookViewState.loaded;
    addTearDown(provider.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<BookProvider>.value(
        value: provider,
        child: const MaterialApp(home: HomeCrudPage()),
      ),
    );

    expect(find.text('Available book'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Dipinjam'));
    await tester.pump();

    expect(find.text('Available book'), findsNothing);
    expect(find.text('Tidak ada buku yang sedang dipinjam.'), findsOneWidget);
  });

  testWidgets('saves an edited book and closes the form safely', (
    tester,
  ) async {
    const nativeChannel = MethodChannel(
      'com.nim2411500034.perpustakaan_mini/native',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          nativeChannel,
          (_) async => throw MissingPluginException(),
        );
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(nativeChannel, null),
    );

    final firestoreService = _FakeFirestoreService();
    final provider = BookProvider(
      firestoreService: firestoreService,
      firebaseAuth: _FakeFirebaseAuth(),
    );
    provider.books = [
      const BookModel(
        id: 'book-1',
        title: 'Initial title',
        author: 'Author',
        status: 'Tersedia',
        borrower: '',
      ),
    ];
    provider.state = BookViewState.loaded;
    addTearDown(provider.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<BookProvider>.value(
        value: provider,
        child: const MaterialApp(home: HomeCrudPage()),
      ),
    );
    await tester.pump();

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dipinjam').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'Test borrower');

    final saveButton = find.text('Simpan Perubahan');
    await tester.ensureVisible(saveButton);
    await tester.pump();
    await tester.tap(saveButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(firestoreService.updatedBook?.status, 'Dipinjam');
    expect(firestoreService.updatedBook?.borrower, 'Test borrower');
    expect(find.text('Edit Buku'), findsNothing);
  });
}

BookProvider _loadedBookProvider() {
  final provider = BookProvider(
    firestoreService: _FakeFirestoreService(),
    firebaseAuth: _FakeFirebaseAuth(),
  );
  provider.state = BookViewState.loaded;
  return provider;
}

class _FakeFirestoreService implements FirestoreService {
  BookModel? updatedBook;

  @override
  Future<void> updateBook(BookModel book) async {
    updatedBook = book;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFirebaseAuth implements FirebaseAuth {
  @override
  User? get currentUser => null;

  @override
  Stream<User?> authStateChanges() => const Stream<User?>.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
