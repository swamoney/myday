/* =====================================================================
   MyDay - THE ONE LIST OF TABLES  (ND-185, stage 1 of the new My Day, 17 Dec 2026)
   =====================================================================
   Every table the app writes to is named here, ONCE. Three places read this list:
     - the Hub's complete backup   (note-editor.js, exportLibrary)
     - restore.html                (puts a backup back)
     - audit.html                  (checks a backup against the database)
   Before this file each of the three kept its own copy, and twice a table was added to
   the app but not to a copy, so its data sat outside every backup, silently (AUD-1).

   TO ADD A TABLE: add ONE line here, in the order it must be restored
   (a table that others point to comes before them). Nothing else to edit.

   name      the table in the database
   label     the words restore.html and audit.html show for it
   key       what makes a row the same row when a backup is put back
   sort      a column that never repeats within the table, so reading it in pages of 1,000
             never skips or doubles a row. null = the table has one row per person.
             Left out = 'created_at' (the older tables).
   optional  true ONLY for a table that may not have been created in the database yet.
             A missing optional table is skipped quietly and listed in the backup under
             "not_created". REMOVE the word once the table exists on the live database,
             so that a table that later goes missing is reported loudly, not skipped.
             17 Dec 2026 (ND-197, stage 2A): the eleven nd_ tables now exist on the live
             database, so the word was removed from them. No table is optional today.
             27 Dec 2026 (AR-1, AR-2): the two yr_ tables of the annual review were optional until
             sql/yr_setup.sql had been run on the live database; it has, so no table is optional today.
   ===================================================================== */
(function () {
  var T = [
    { name: 'entries',             label: 'My Day (old) \u2014 daily logs',         key: 'user_id,entry_date', sort: 'entry_date' },
    { name: 'user_prefs',          label: 'Settings',                                key: 'user_id',            sort: null },
    { name: 'bookmarks',           label: 'My Favourites',                           key: 'id' },
    { name: 'iw_entries',          label: 'My Why \u2014 Inner Life entries',        key: 'id' },
    { name: 'wip_notes',           label: 'My Why \u2014 whiteboard notes',          key: 'id' },
    { name: 'why_pillars',         label: 'My Why \u2014 pillars/roadmaps',          key: 'id' },
    { name: 'why_journeys',        label: 'My Why \u2014 journey pages',             key: 'id',                 sort: 'updated_at' },
    { name: 'why_mantras',         label: 'My Why \u2014 mantras & musings',         key: 'id' },
    { name: 'why_circle',          label: 'My Circle',                               key: 'id' },
    { name: 'why_priority',        label: 'My Priority',                             key: 'id' },
    /* bucket_items is NOT here on purpose: the table was retired on 22 Sep 2026. Bucket List items live in why_decisions. */
    { name: 'why_places',          label: 'My Explore List',                         key: 'id' },
    { name: 'why_place_visits',    label: 'My Explore List \u2014 visits',           key: 'id' },
    { name: 'wealth_holdings',     label: 'My Wealth \u2014 holdings',               key: 'id' },
    { name: 'wealth_snapshots',    label: 'My Wealth \u2014 history',                key: 'id',                 sort: 'on_date' },
    { name: 'wealth_meta',         label: 'My Wealth \u2014 settings',               key: 'user_id',            sort: null },
    { name: 'money_decisions',     label: 'My Wealth \u2014 decisions',              key: 'id' },
    { name: 'why_decisions',       label: 'My Why \u2014 decisions and Bucket List', key: 'id' },
    { name: 'why_mind',            label: 'My Mind \u2014 loops',                    key: 'id' },
    { name: 'attachments',         label: 'The album \u2014 photo records',          key: 'id' },
    { name: 'why_decision_points', label: 'My Why \u2014 decision checklist',        key: 'id' },
    { name: 'day_budgets',         label: 'My Day (old) \u2014 month budgets',       key: 'id' },
    { name: 'note_versions',       label: 'Version history',                         key: 'id',                 sort: 'saved_at' },
    { name: 'why_bin',             label: 'My Why \u2014 the Bin',                   key: 'id' },

    /* ----- the new My Day (ND). Lists first, then the days and the money lines that point to them. ----- */
    { name: 'nd_types',      label: 'New My Day \u2014 types',                   key: 'id',                         sort: 'id' },
    { name: 'nd_people',     label: 'New My Day \u2014 people',                  key: 'id',                         sort: 'id' },
    { name: 'nd_places',     label: 'New My Day \u2014 places',                  key: 'id',                         sort: 'id' },
    { name: 'nd_paid_by',    label: 'New My Day \u2014 paid-by list',            key: 'id',                         sort: 'id' },
    { name: 'nd_repeats',    label: 'New My Day \u2014 repeating items',         key: 'id',                         sort: 'id' },
    { name: 'nd_repeat_log', label: 'New My Day \u2014 repeating item history',  key: 'user_id,repeat_id,period',   sort: 'id' },
    { name: 'nd_budgets',    label: 'New My Day \u2014 budgets',                 key: 'user_id,ym,bucket',          sort: 'id' },
    { name: 'nd_settings',   label: 'New My Day \u2014 remembered choices',      key: 'user_id,key',                sort: 'id' },
    { name: 'nd_days',       label: 'New My Day \u2014 days',                    key: 'user_id,day',                sort: 'id' },
    { name: 'nd_lines',      label: 'New My Day \u2014 money lines',             key: 'id',                         sort: 'id' },
    { name: 'nd_checks',     label: 'New My Day \u2014 check records',           key: 'id',                         sort: 'id' },

    /* ----- the annual review (yr), AR-1, 27 Dec 2026. The year first, then its answers. -----
       27 Dec 2026: sql/yr_setup.sql was run on the live database and the audit said MATCH for both, so the word optional came off. */
    { name: 'yr_reviews',    label: 'Annual review \u2014 years',                key: 'user_id,year',               sort: 'id' },
    { name: 'yr_answers',    label: 'Annual review \u2014 answers',              key: 'user_id,year,qkey',          sort: 'id' }
  ];
  T.forEach(function (t) { if (!Object.prototype.hasOwnProperty.call(t, 'sort')) t.sort = 'created_at'; });
  window.MYDAY_TABLES = T;
})();
