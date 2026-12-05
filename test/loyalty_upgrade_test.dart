import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wimalasooriya_farm/models/farm_models.dart';
import 'package:wimalasooriya_farm/providers/farm_providers.dart';
import 'package:wimalasooriya_farm/screens/customer_home_screen.dart';
import 'package:wimalasooriya_farm/utils/loyalty_helper.dart';
import 'package:wimalasooriya_farm/utils/phone_call_helper.dart';
import 'package:wimalasooriya_farm/widgets/loyalty_badge_guide_sheet.dart';
import 'package:wimalasooriya_farm/widgets/loyalty_badge_icon.dart';
import 'package:wimalasooriya_farm/widgets/loyalty_quick_rewards_strip.dart';
import 'package:wimalasooriya_farm/widgets/loyalty_status_card.dart';

void main() {
  group('LoyaltyHelper thresholds & fallback', () {
    test('maps exact egg thresholds to expected tiers', () {
      expect(LoyaltyHelper.tierFromEggs(0), LoyaltyTier.none);
      expect(LoyaltyHelper.tierFromEggs(1), LoyaltyTier.bronze);
      expect(LoyaltyHelper.tierFromEggs(999), LoyaltyTier.bronze);
      expect(LoyaltyHelper.tierFromEggs(1000), LoyaltyTier.silver);
      expect(LoyaltyHelper.tierFromEggs(4999), LoyaltyTier.silver);
      expect(LoyaltyHelper.tierFromEggs(5000), LoyaltyTier.gold);
      expect(LoyaltyHelper.tierFromEggs(14999), LoyaltyTier.gold);
      expect(LoyaltyHelper.tierFromEggs(15000), LoyaltyTier.platinum);
    });

    test('computes fallback tier locally when stored tier is missing or stale', () {
      expect(
        LoyaltyHelper.resolveDisplayTier(
          rawTier: 'None',
          lifetimeEggsPurchased: 1200,
        ),
        LoyaltyTier.silver,
      );
      expect(
        LoyaltyHelper.resolveDisplayTier(
          rawTier: null,
          lifetimeEggsPurchased: 5500,
        ),
        LoyaltyTier.gold,
      );
      expect(
        LoyaltyHelper.resolveDisplayTier(
          rawTier: 'Gold',
          lifetimeEggsPurchased: 0,
        ),
        LoyaltyTier.gold,
      );
    });
  });

  group('Model null-safety & security rule compliance', () {
    test('AppUser.fromMap defaults missing loyalty fields safely and toMap excludes admin-managed fields', () {
      final legacyUser = AppUser.fromMap({
        'name': 'Test Shop',
        'email': 'shop@example.com',
        'role': 'Customer',
      }, 'uid-123');

      expect(legacyUser.loyaltyPoints, 0);
      expect(legacyUser.lifetimeEggsPurchased, 0);
      expect(legacyUser.loyaltyTier, 'None');
      expect(legacyUser.eggBagBalance, 0);
      expect(legacyUser.eggBagCarryOver, 0);
      expect(legacyUser.totalEggBagClaimed, 0);

      final map = legacyUser.toMap();
      expect(map.containsKey('loyaltyPoints'), isFalse);
      expect(map.containsKey('lifetimeEggsPurchased'), isFalse);
      expect(map.containsKey('loyaltyTier'), isFalse);
      expect(map.containsKey('eggBagBalance'), isFalse);
      expect(map.containsKey('eggBagCarryOver'), isFalse);
      expect(map.containsKey('totalEggBagClaimed'), isFalse);
    });

    test('CustomerOrder.fromMap handles legacy orders and credited orders safely', () {
      final legacyOrder = CustomerOrder.fromMap({
        'customerId': 'u1',
        'quantity': 300,
        'unitPrice': 40,
        'totalPrice': 12000,
      }, 'ord-1');

      expect(legacyOrder.loyaltyCredited, isFalse);
      expect(legacyOrder.earnedLoyaltyPoints, 0);
      expect(legacyOrder.earnedBagEggs, 0);

      final creditedOrder = CustomerOrder.fromMap({
        'customerId': 'u1',
        'quantity': 300,
        'unitPrice': 40,
        'totalPrice': 12000,
        'loyaltyCredited': true,
        'earnedLoyaltyPoints': 300,
        'earnedBagEggs': 3,
      }, 'ord-2');

      expect(creditedOrder.loyaltyCredited, isTrue);
      expect(creditedOrder.earnedLoyaltyPoints, 300);
      expect(creditedOrder.earnedBagEggs, 3);
    });
  });

  group('PhoneCallHelper sanitization', () {
    test('strips spaces, dashes, and parentheses while preserving leading +', () {
      expect(PhoneCallHelper.sanitizePhoneNumber('+94 (77) 123-4567'), '+94771234567');
      expect(PhoneCallHelper.sanitizePhoneNumber('077 123 4567'), '0771234567');
      expect(PhoneCallHelper.sanitizePhoneNumber('   ---  '), '');
    });
  });

  group('Compact 360dp / 720px UI rendering without overflow', () {
    testWidgets('LoyaltyBadgeIcon, StatusCard, EggBagSection, and GuideSheet render cleanly', (tester) async {
      tester.view.physicalSize = const Size(720, 1480);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final sampleUser = AppUser(
        uid: 'cust-1',
        name: 'Perera Bakery',
        email: 'perera@example.com',
        role: 'Customer',
        shopName: 'Perera Super Bakery & Grocery Store',
        loyaltyPoints: 4350,
        lifetimeEggsPurchased: 4350,
        loyaltyTier: 'Silver',
        eggBagBalance: 12,
        eggBagCarryOver: 50,
        totalEggBagClaimed: 31,
      );

      final claims = [
        EggBagClaim(
          id: 'c1',
          customerId: 'cust-1',
          customerName: 'Perera Bakery',
          claimedCount: 5,
          status: 'pending',
          createdAt: DateTime(2026, 12, 1, 10, 30),
        ),
        EggBagClaim(
          id: 'c2',
          customerId: 'cust-1',
          customerName: 'Perera Bakery',
          claimedCount: 10,
          status: 'fulfilled',
          createdAt: DateTime(2026, 11, 20, 9, 0),
          fulfilledAt: DateTime(2026, 11, 22, 14, 0),
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            customerEggBagClaimsStreamProvider.overrideWith((ref) => Stream.value(claims)),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        LoyaltyBadgeIcon(tierName: 'None', size: LoyaltyBadgeSize.small),
                        LoyaltyBadgeIcon(tierName: 'Bronze', size: LoyaltyBadgeSize.small),
                        LoyaltyBadgeIcon(tierName: 'Silver', size: LoyaltyBadgeSize.medium),
                        LoyaltyBadgeIcon(tierName: 'Gold', size: LoyaltyBadgeSize.medium),
                        LoyaltyBadgeIcon(tierName: 'Platinum', size: LoyaltyBadgeSize.large),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LoyaltyAndEggBagSection(user: sampleUser),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 600,
                      child: LoyaltyBadgeGuideSheet(user: sampleUser),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Silver Tier'), findsOneWidget);
      expect(find.text('Claim Eggs'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Fulfilled'), findsOneWidget);
      expect(find.text('Loyalty & Badge Guide'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('LoyaltyQuickRewardsStrip renders compactly on 720px screen and handles tap', (tester) async {
      tester.view.physicalSize = const Size(720, 1480);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var tapped = false;
      final user = AppUser(
        uid: 'cust-2',
        name: 'Kasun',
        email: 'kasun@example.com',
        role: 'Customer',
        loyaltyTier: 'Gold',
        lifetimeEggsPurchased: 6000,
        eggBagBalance: 14,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(18),
              child: LoyaltyQuickRewardsStrip(
                user: user,
                onTap: () => tapped = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Gold'), findsOneWidget);
      expect(find.text('Egg Bag: 14'), findsOneWidget);
      await tester.tap(find.byType(LoyaltyQuickRewardsStrip));
      await tester.pump();
      expect(tapped, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('CustomerHomeScreen renders restored d46e884 Commercial Order Card and Quick Strip cleanly on 720x1600', (tester) async {
      tester.view.physicalSize = const Size(720, 1600);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final user = AppUser(
        uid: 'cust-home-1',
        name: 'Kasun Perera',
        email: 'kasun@example.com',
        role: 'Customer',
        shopName: 'Perera Bakery',
        shopAddress: '142 Kandy Road, Kurunegala',
        latitude: 7.4675,
        longitude: 80.6234,
        loyaltyTier: 'Silver',
        lifetimeEggsPurchased: 1500,
        eggBagBalance: 8,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserStreamProvider.overrideWith((ref) => Stream.value(user)),
            farmSettingsStreamProvider.overrideWith(
              (ref) => Stream.value(FarmSettings(unitEggPrice: 42.50)),
            ),
            customerNotificationsStreamProvider.overrideWith((ref) => Stream.value(const [])),
          ],
          child: const MaterialApp(
            home: CustomerHomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(LoyaltyQuickRewardsStrip), findsOneWidget);
      expect(find.text("Today's Unit Egg Price"), findsOneWidget);
      expect(find.text('Rs. 42.50'), findsOneWidget);
      expect(find.text('Place Commercial Order'), findsOneWidget);
      expect(find.text('PLACE ORDER NOW'), findsOneWidget);
      expect(find.text('Order Tracking & History'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('CustomerHomeScreen handles large 1.4x font scale on 720x1600 without overflow', (tester) async {
      tester.view.physicalSize = const Size(720, 1600);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final user = AppUser(
        uid: 'cust-home-2',
        name: 'Kasun Perera',
        email: 'kasun@example.com',
        role: 'Customer',
        shopName: 'Perera Bakery & Distributors',
        shopAddress: '142 Kandy Road, Kurunegala',
        loyaltyTier: 'Gold',
        lifetimeEggsPurchased: 5500,
        eggBagBalance: 20,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserStreamProvider.overrideWith((ref) => Stream.value(user)),
            farmSettingsStreamProvider.overrideWith(
              (ref) => Stream.value(FarmSettings(unitEggPrice: 42.50)),
            ),
            customerNotificationsStreamProvider.overrideWith((ref) => Stream.value(const [])),
          ],
          child: const MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(1.4)),
              child: CustomerHomeScreen(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('PLACE ORDER NOW'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('SupportChatMessage.fromMap reads text, fallbacks, timestamps, and isFromCurrentUser', () {
      final msg1 = SupportChatMessage.fromMap({'text': 'Hello', 'senderRole': 'customer', 'senderId': 'u1'}, 'm1');
      final msg2 = SupportChatMessage.fromMap({'message': 'Hi there', 'senderRole': 'admin', 'senderId': 'adm'}, 'm2');
      final msg3 = SupportChatMessage.fromMap({'body': 'Order ready', 'senderRole': ''}, 'm3');
      final msg4 = SupportChatMessage.fromMap({'content': 'Dispatched', 'senderId': 'u1', 'timestamp': 1700000000000}, 'm4');

      expect(msg1.text, 'Hello');
      expect(msg1.isCustomer, isTrue);
      expect(msg1.isFromCurrentUser('u1'), isTrue);
      expect(msg2.text, 'Hi there');
      expect(msg2.isCustomer, isFalse);
      expect(msg2.isFromCurrentUser('u1'), isFalse);
      expect(msg3.text, 'Order ready');
      expect(msg3.isFromCurrentUser('u1'), isFalse);
      expect(msg4.text, 'Dispatched');
      expect(msg4.createdAt, isNotNull);
      expect(msg4.isFromCurrentUser('u1'), isTrue);
    });
  });
}
