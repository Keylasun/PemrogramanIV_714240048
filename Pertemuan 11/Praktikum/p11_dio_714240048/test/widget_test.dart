import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p11_dio_714240048/main.dart';
import 'package:p11_dio_714240048/user.dart';
import 'package:p11_dio_714240048/user_card.dart';
import 'package:p11_dio_714240048/user_update_card.dart';

void main() {
  testWidgets('HomePage displays REST API (DIO) UI and initial no data state',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('REST API (DIO)'), findsOneWidget);
    expect(find.text('GET'), findsOneWidget);
    expect(find.text('POST'), findsOneWidget);
    expect(find.text('PUT'), findsOneWidget);
    expect(find.text('DELETE'), findsOneWidget);
    expect(find.text('Model Class User Example'), findsOneWidget);
    expect(find.text('Reset'), findsOneWidget);
    expect(find.text('Result'), findsOneWidget);
    expect(find.text('-'), findsOneWidget);
    expect(find.text('no data'), findsOneWidget);
  });

  test('Model classes parse JSON and override toString properly', () {
    final created = UserCreate.fromJson({
      'id': '804',
      'name': 'Keyla Sun',
      'job': 'Developer',
    });
    expect(created.id, '804');
    expect(created.name, 'Keyla Sun');
    expect(created.job, 'Developer');
    expect(created.createdAt, isNotNull);
    expect(created.toString(), contains('id=804'));
    expect(created.toString(), contains('name=Keyla Sun'));

    final updated = UserUpdate.fromJson({
      'name': 'Jarjit Ahay',
      'job': 'Pelajar',
    });
    expect(updated.name, 'Jarjit Ahay');
    expect(updated.job, 'Pelajar');
    expect(updated.updatedAt, isNotNull);
    expect(updated.toString(), contains('name=Jarjit Ahay'));
    expect(updated.toString(), contains('updatedAt='));
  });

  testWidgets('UserCard and UserUpdateCard render fields correctly',
      (WidgetTester tester) async {
    final usrCreate = UserCreate(
      id: '755',
      name: 'Ciro Culo',
      job: 'Actor',
      createdAt: '12/1/2026 8:00 PM',
    );
    final usrUpdate = UserUpdate(
      name: 'Jarjit Ahay',
      job: 'Pelajar',
      updatedAt: '12/1/2026 8:05 PM',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              UserCard(usrCreate: usrCreate),
              UserUpdateCard(usrUpdate: usrUpdate),
            ],
          ),
        ),
      ),
    );

    expect(find.text(': 755'), findsOneWidget);
    expect(find.text(': Ciro Culo'), findsOneWidget);
    expect(find.text(': Actor'), findsOneWidget);
    expect(find.text(': Jarjit Ahay'), findsOneWidget);
    expect(find.text(': Pelajar'), findsOneWidget);
    expect(find.text('Updated At'), findsOneWidget);
  });
}
