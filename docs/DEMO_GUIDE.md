# Demo script (about 2 minutes)

Start from a clean state: Profile → Settings → **Reset demo data** (or restart the app).

1. Launch: `flutter run --dart-define=USE_MOCK=true`. Splash → onboarding (swipe 3 pages or **Skip**).
2. Login screen shows the **Demo mode** banner. Tap **Continue as Demo User**.
3. Home: greeting, categories, **Featured stores**, **Near you**. Pull down to refresh.
4. Tap the **Coffee** category → Stores tab filters to *Bean & Brew*. Tap **All**. Type `burger` in search → *Burger Lab*.
5. Open **Burger Lab**. Add *Classic Smash* (the button turns into a quantity stepper); tap + once → 2 items. Optional: try *Fresh Lemonade* alone later to see the minimum-order rule.
6. Tap **View cart**. Check subtotal EGP 240.00, delivery EGP 20.00, total EGP 260.00. Change quantity with − / +.
7. **Checkout**. The form is pre-filled. Clear *Street address* and press the button once to show validation, then refill. Pick **Cash on Delivery** (or *Card (demo)* to show the simulated-payment label).
8. **Place demo order** → confirmation screen (labelled as simulated).
9. **View order details** → status timeline, items, totals. Go back.
10. **Track order**: status advances automatically (~20 s): received → confirmed → preparing → on the way (courier marker moves) → delivered.
11. **Back to order history**: the order now shows *Delivered* under Past orders (together with seed order SD-1000).
12. Profile → **Edit profile** (change the name, save) → Home greeting updates. **Log out** → login screen.

Edge cases worth showing: *Green Corner Grocer* is closed; *Olive Oil* (Fresh Basket Market) is sold out; *Strawberry Tart* (Golden Crust Bakery) is limited to 2; adding from a second store asks to start a new cart.
