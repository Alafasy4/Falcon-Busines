import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2"

serve(async (req) => {
  try {
    const payload = await req.json()
    console.log("AzamPay Callback Payload:", payload)

    // AzamPay Webhook Payload structure:
    // {
    //   "msisdn": "255754XXXXXX",
    //   "amount": "1000",
    //   "message": "Success",
    //   "utilityref": "FALCON-12345",
    //   "operator": "Mpesa",
    //   "reference": "AZM12345",
    //   "transactionstatus": "success",
    //   "substatus": "success"
    // }

    const utilityRef = payload.utilityref
    const status = payload.transactionstatus

    if (!utilityRef) {
      return new Response(JSON.stringify({ error: "Missing utilityref" }), { status: 400 })
    }

    const supabase = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )

    let paymentStatus = 'failed'
    if (status?.toLowerCase() === 'success') {
      paymentStatus = 'completed'
    }

    const { data, error } = await supabase
      .from('orders')
      .update({
        payment_status: paymentStatus,
        status: paymentStatus === 'completed' ? 'accepted' : 'pending'
      })
      .eq('payment_ref', utilityRef)
      .select()

    if (error) throw error

    return new Response(JSON.stringify({ message: "Callback processed" }), {
      headers: { "Content-Type": "application/json" },
      status: 200
    })
  } catch (error) {
    console.error("AzamPay Callback Error:", error.message)
    return new Response(JSON.stringify({ error: error.message }), { status: 500 })
  }
})
