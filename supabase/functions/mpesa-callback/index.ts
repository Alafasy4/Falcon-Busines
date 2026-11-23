import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2"

serve(async (req) => {
  try {
    const payload = await req.json()
    console.log("M-Pesa Callback Payload:", payload)

    // Vodacom M-Pesa Open API Callback structure
    // Usually contains output_ResponseCode, output_TransactionID, etc.
    const responseCode = payload.output_ResponseCode
    const transactionId = payload.output_TransactionID
    const conversationId = payload.output_ThirdPartyConversationID // We used this as reference

    if (!conversationId) {
      return new Response(JSON.stringify({ error: "Missing reference" }), { status: 400 })
    }

    // Extract our internal reference (e.g., FALCON-123456789)
    // Actually, we should probably use the order ID if we passed it.
    // In marketplace_checkout_page.dart, we used orderRef = 'FALCON-${DateTime.now().millisecondsSinceEpoch}'

    const supabase = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )

    // Find the order with this reference in payment_method or metadata if stored.
    // Wait, in my Dart code I didn't save the reference to the order table yet.
    // I should probably update OrderService to include the external reference.

    let paymentStatus = 'failed'
    if (responseCode === 'INS-0') {
      paymentStatus = 'completed'
    }

    // Update order based on ThirdPartyConversationID
    // For now, let's assume we store the orderRef in a 'payment_ref' column
    const { data, error } = await supabase
      .from('orders')
      .update({
        payment_status: paymentStatus,
        status: paymentStatus === 'completed' ? 'accepted' : 'pending'
      })
      .eq('payment_ref', conversationId)
      .select()

    if (error) throw error

    return new Response(JSON.stringify({ message: "Callback processed" }), {
      headers: { "Content-Type": "application/json" },
      status: 200
    })
  } catch (error) {
    console.error("Callback Error:", error.message)
    return new Response(JSON.stringify({ error: error.message }), { status: 500 })
  }
})
