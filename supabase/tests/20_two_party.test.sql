-- An entry counts only when both the jeweller and the karigar confirmed it.
begin;

do $$
declare
  v_issue   uuid;
  v_issue2  uuid;
  v_return  uuid;
  v_status  text;
begin
  perform tests.login(tests.jeweller());
  v_issue := tests.add_entry(tests.job_a(), 'issue', 50000);

  -- Nobody has confirmed: pending, counts for nothing.
  perform tests.assert_eq((select status from entry_status where entry_id = v_issue),
                          'pending', 'no confirmations: pending');
  perform tests.assert_eq((tests.balances(tests.job_a())).issued_fine_mg, 0::bigint,
                          'no confirmations: not counted');

  -- Jeweller only: still pending, still not counted.
  perform tests.decide(v_issue, 'confirmed');
  select status into v_status from entry_status where entry_id = v_issue;
  perform tests.assert_eq(v_status, 'pending', 'jeweller only: pending');
  perform tests.assert_eq((tests.balances(tests.job_a())).issued_fine_mg, 0::bigint,
                          'jeweller only: not counted');

  -- The karigar flags it: flagged, not counted.
  perform tests.login(tests.karigar());
  perform tests.decide(v_issue, 'flagged');
  perform tests.assert_eq((select status from entry_status where entry_id = v_issue),
                          'flagged', 'karigar flagged: flagged');
  perform tests.assert_eq((tests.balances(tests.job_a())).issued_fine_mg, 0::bigint,
                          'flagged: not counted');

  -- He cannot change his mind by deciding again (append-only, one each).
  perform tests.assert_raises(
    format('insert into entry_confirmations (entry_id, party_id, decision)
            values (%L, auth.uid(), %L)', v_issue, 'confirmed'),
    'duplicate key', 'second decision by the same party');

  -- Karigar only on a return: not counted.
  v_return := tests.add_entry(tests.job_a(), 'return_piece', 47700);
  perform tests.decide(v_return, 'confirmed');
  perform tests.assert_eq((tests.balances(tests.job_a())).returned_fine_mg, 0::bigint,
                          'karigar only: return not counted');

  -- The jeweller cannot confirm for the karigar: naming the karigar as the
  -- party is ignored and the row is recorded as the jeweller's own.
  perform tests.login(tests.jeweller());
  v_issue2 := tests.add_entry(tests.job_a(), 'issue', 10000);
  insert into entry_confirmations (entry_id, party_id, decision)
  values (v_issue2, tests.karigar(), 'confirmed');
  perform tests.assert_eq(
    (select party_id from entry_confirmations where entry_id = v_issue2),
    tests.jeweller(), 'party is always the logged-in user');
  perform tests.assert_eq((select agreed from entry_status where entry_id = v_issue2),
                          false, 'still one-sided');

  -- Both confirm: agreed, and now it counts.
  perform tests.login(tests.karigar());
  perform tests.decide(v_issue2, 'confirmed');
  perform tests.assert_eq((select status from entry_status where entry_id = v_issue2),
                          'agreed', 'both confirmed: agreed');
  perform tests.assert_eq((tests.balances(tests.job_a())).issued_fine_mg, 9160::bigint,
                          'only the agreed issue counts');
end
$$;

rollback;
\echo 'PASS 20_two_party'
