onRecordCreateRequest(function (e) {
   var start = new Date(e.record.get("start_at_utc")).getTime();
   var now = Date.now();
   var cutoffMs = 5 * 60 * 1000;

   if (!start || isNaN(start)) {
      throw new Error("Invalid start_at_utc");
   }

   if (now + cutoffMs > start) {
      throw new Error("Signups close 5 minutes before the slot starts.");
   }

   e.next();
}, "slot_signups");