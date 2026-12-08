import 'package:dio_contact/main.dart';
import 'package:dio_contact/model/contact_model.dart';
import 'package:dio_contact/view/widget/contact_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('HomePage displays Contacts API UI properly',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Contacts API'), findsOneWidget);
    expect(find.text('POST'), findsOneWidget);
    expect(find.text('Refresh Data'), findsOneWidget);
    expect(find.text('Reset'), findsOneWidget);
    expect(find.text('List Contact'), findsOneWidget);
    expect(find.text('-'), findsOneWidget);
  });

  test('Contact models serialize and deserialize properly', () {
    final model = ContactsModel.fromJson({
      '_id': '658acef33d71a18a70d26c13',
      'nama_kontak': 'Keyla Sun',
      'nomor_hp': '081234567890',
    });
    expect(model.id, '658acef33d71a18a70d26c13');
    expect(model.namaKontak, 'Keyla Sun');
    expect(model.nomorHp, '081234567890');
    expect(model.toJson()['nama_kontak'], 'Keyla Sun');

    final postRes = ContactResponse.fromJson({
      'inserted_id': '658beed16cd83e0dc34f1540',
      'message': 'Data berhasil disimpan.',
      'status': 201,
    });
    expect(postRes.insertedId, '658beed16cd83e0dc34f1540');
    expect(postRes.status, 201);

    final putRes = ContactResponse.fromJson({
      'message': 'Data berhasil diupdate.',
      'status': 200,
    });
    expect(putRes.insertedId, isNull);
    expect(putRes.status, 200);
  });

  testWidgets('ContactCard hides ID row when insertedId is null',
      (WidgetTester tester) async {
    final putRes = ContactResponse(
      insertedId: null,
      message: 'Data berhasil diupdate.',
      status: 200,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ContactCard(
            ctRes: putRes,
            onDismissed: () {},
          ),
        ),
      ),
    );

    expect(find.text('ID'), findsNothing);
    expect(find.text('Message'), findsOneWidget);
    expect(find.text(': Data berhasil diupdate.'), findsOneWidget);
    expect(find.text('Status'), findsOneWidget);
    expect(find.text(': 200'), findsOneWidget);
  });
}
