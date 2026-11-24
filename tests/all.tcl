package require tcltest
namespace import ::tcltest::test
set root [file dirname [file dirname [file normalize [info script]]]]
set auto_path [linsert $auto_path 0 $root]
package require stripe-sdk-tcl-subscriptions
set pipe [open [list | [info nameofexecutable] [file join $root tests server.tcl]] r+]
try {
    if {[gets $pipe port]<0 || ![string is integer -strict $port]} {error "loopback fixture failed"}
    set client [::stripe::subscriptions::Client new -api_key sk_test_fixture -base_url http://127.0.0.1:$port/v1]
    foreach {command verb target} {
        {products list_features prod_A} GET /v1/products/prod_A/features
        {prices search -params {query {active:'true'}}} GET /v1/prices/search?query=active%3A%27true%27
        {plans retrieve plan_A} GET /v1/plans/plan_A
        {subscriptions create} POST /v1/subscriptions
        {subscriptions update sub_A} POST /v1/subscriptions/sub_A
        {subscriptions cancel sub_A} DELETE /v1/subscriptions/sub_A
        {subscription_items create} POST /v1/subscription_items
        {subscription_schedules release sub_sched_A} POST /v1/subscription_schedules/sub_sched_A/release
        {invoices create_preview} POST /v1/invoices/create_preview
        {invoices update_line in_A il_A} POST /v1/invoices/in_A/lines/il_A
        {invoice_items delete ii_A} DELETE /v1/invoiceitems/ii_A
        {invoice_payments list -params {invoice in_A}} GET /v1/invoice_payments?invoice=in_A
        {customers retrieve cus_A} GET /v1/customers/cus_A
    } {
        test "route-[lrange $command 0 1]" {dispatch through the core HTTP transport} -body {
            set result [$client {*}$command]
            list [dict get $result verb] [dict get $result path]
        } -result [list $verb $target]
    }
    test body-1 {preserve nested subscription fields and idempotency header} -body {
        set result [$client subscriptions create -params {customer cus_A {items[0][price]} price_A} -idempotency_key order_A]
        list [dict get $result body] [dict get $result key]
    } -result {customer=cus_A&items%5B0%5D%5Bprice%5D=price_A order_A}
    test isolation-1 {loading billing leaves the standalone core client API intact} -body {
        expr {"subscriptions" ni [info class methods ::stripe::Client]}
    } -result 1
} finally {
    if {[info exists client]} {$client destroy}
    close $pipe write
    close $pipe
}
set failed $::tcltest::numTests(Failed)
::tcltest::cleanupTests
exit [expr {$failed>0}]
