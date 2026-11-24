# stripe-sdk-tcl-subscriptions

Private Tcl bindings for Stripe Billing, based on the `2026-09-30.endive` spec. The client extends `stripe-sdk-tcl-core 0.1.1` and uses its transport, authentication, error codes, and request options.

```tcl
package require stripe-sdk-tcl-subscriptions
set stripe [::stripe::subscriptions::Client new -api_key $secretKey]
try {
    set page [$stripe prices list -params {active true limit 20}]
    set subscription [$stripe subscriptions create -params [list customer $customerId \
        {items[0][price]} $priceId payment_behavior default_incomplete] -idempotency_key $orderId]
    $stripe subscriptions update [dict get $subscription id] -params {cancel_at_period_end true}
} finally {$stripe destroy}
```

| Resource | Coverage |
| --- | --- |
| products, prices, plans | Catalog management, product features, product and price search |
| subscriptions, subscription_items | Creation, changes, search, pause, resume, period-end and immediate cancellation |
| subscription_schedules | Create, retrieve, update, list, release and cancel |
| invoices | Previews, line items, attached payments, collection, finalization and voiding |
| invoice_items, invoice_payments | Manage invoice items and inspect invoice payments |

Use `$stripe subscriptions cancel $id` for immediate cancellation. Pass pagination fields in `-params` and read the returned Stripe dictionary. The route table lists every action. Stripe assigns provider IDs. Pass the application's stable, prefixed KSUID as the idempotency key for each logical POST.

Install with `ttrek install -y -registry ../private-ttrek-registry -add-pubreg` from the checkout and run `make test`.
