import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// تأكد إن المسار ده متطابق مع اسم مشروعك
import 'package:initial_project_structure/main.dart';

void main() {
  testWidgets('App should build successfully', (WidgetTester tester) async {
    // بناء التطبيق الخاص بنا
    await tester.pumpWidget(const ArtifactApp());

    // التحقق من ظهور إحدى الكلمات الموجودة في شاشة البداية
    expect(find.text('Detecting Archaeological\nArtifacts'), findsOneWidget);
  });
}