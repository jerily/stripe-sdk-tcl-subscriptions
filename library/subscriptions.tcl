package require stripe-sdk-tcl-core 0.1.1

namespace eval ::stripe::subscriptions {
    variable routes {
        products {
            list                {get {}}
            create              {post {}}
            search              {get search}
            delete              {delete :id}
            retrieve            {get :id}
            update              {post :id}
            list_features       {get :product/features}
            add_feature         {post :product/features}
            remove_feature      {delete :product/features/:id}
            retrieve_feature    {get :product/features/:id}
        }
        prices {
            list                {get {}}
            create              {post {}}
            search              {get search}
            retrieve            {get :price}
            update              {post :price}
        }
        plans {
            list                {get {}}
            create              {post {}}
            delete              {delete :plan}
            retrieve            {get :plan}
            update              {post :plan}
        }
        subscriptions {
            list                {get {}}
            create              {post {}}
            search              {get search}
            cancel              {delete :subscription_exposed_id}
            retrieve            {get :subscription_exposed_id}
            update              {post :subscription_exposed_id}
            delete_discount     {delete :subscription_exposed_id/discount}
            migrate             {post :subscription/migrate}
            pause               {post :subscription/pause}
            resume              {post :subscription/resume}
        }
        subscription_items {
            list                {get {}}
            create              {post {}}
            delete              {delete :item}
            retrieve            {get :item}
            update              {post :item}
        }
        subscription_schedules {
            list                {get {}}
            create              {post {}}
            retrieve            {get :schedule}
            update              {post :schedule}
            cancel              {post :schedule/cancel}
            release             {post :schedule/release}
        }
        invoices {
            list                {get {}}
            create              {post {}}
            create_preview      {post create_preview}
            search              {get search}
            delete              {delete :invoice}
            retrieve            {get :invoice}
            update              {post :invoice}
            add_lines           {post :invoice/add_lines}
            attach_payment      {post :invoice/attach_payment}
            finalize            {post :invoice/finalize}
            list_lines          {get :invoice/lines}
            update_line         {post :invoice/lines/:line_item_id}
            mark_uncollectible  {post :invoice/mark_uncollectible}
            pay                 {post :invoice/pay}
            remove_lines        {post :invoice/remove_lines}
            send                {post :invoice/send}
            update_lines        {post :invoice/update_lines}
            void                {post :invoice/void}
        }
        invoiceitems {
            list                {get {}}
            create              {post {}}
            delete              {delete :invoiceitem}
            retrieve            {get :invoiceitem}
            update              {post :invoiceitem}
        }
        invoice_payments {
            list                {get {}}
            retrieve            {get :invoice_payment}
        }
    }
}

oo::class create ::stripe::subscriptions::Client {
    superclass ::stripe::Client

    # Resolve billing actions locally and delegate core resources to the parent.
    method Routes {resource} {
        if {[dict exists $::stripe::subscriptions::routes $resource]} {
            return [dict get $::stripe::subscriptions::routes $resource]
        }
        next $resource
    }
}

namespace eval ::stripe::subscriptions {
    foreach resource [dict keys $routes] {
        set method [expr {$resource eq "invoiceitems" ? "invoice_items" : $resource}]
        oo::define Client forward $method my Dispatch $resource
    }
    unset method resource
}

package provide stripe-sdk-tcl-subscriptions 0.1.0
