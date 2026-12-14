# Invoice reply review

Run `bin/demo` from the repository root and open <http://127.0.0.1:3100>. The launcher prepares a local SQLite database. Your browser session keeps its workspace across restarts. The team and role selectors use fictional identities.

1. As the reviewer, request an invoice reply. RubyLLM runs its real tool loop against an in-process scripted transport. Edit the reply and confirm it. The chat above the card shows the new turns.
2. Switch to the team lead in the same team and queue any confirmed reply. Switch teams to see a separate workspace. The outbox is local.
3. To exercise recovery, select **Fail the first follow-up** before requesting another draft. Confirm it, then retry the failed delivery on the card.
4. Try each renderer in the component playground and save a priority.

To deliver follow-ups from a second process, start `DEMO_DELIVERY=worker bin/demo`, confirm a reply and run `bin/demo-worker` in another terminal. The worker delivers pending follow-ups once and exits. `RETRY_FAILED=1 bin/demo-worker` also retries failed ones.

`Chat` and `Message` use RubyLLM's generated persistence schema. `ReviewCatalog` registers trusted views and handles actions. `ReviewDelivery` verifies chat ownership and commits the receipt with the offline transcript. `FollowUpWorker` scans for saved follow-ups and takes each owner from the saved chat. A live integration needs its own queue and remote-effect recovery.

Saved cards keep the contract they were presented with. If you change a schema in `ReviewCatalog`, an older card reports that its contract changed and the rest of the page keeps working.

From this directory, run `RAILS_ENV=test bin/rails db:prepare`, `bin/rails test` and `bin/rails test:system`. The system tests need Chrome. One of them starts `bin/demo` and `bin/demo-worker` against a disposable database. To explore the older customer, ticket and lifecycle examples, run `bin/demo-workbench` from the repository root.
