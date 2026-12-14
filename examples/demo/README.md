# Invoice reply review

Run `bin/demo` from the repository root and open <http://127.0.0.1:3100>. The launcher prepares a local SQLite database. Your browser session keeps its workspace across restarts. The team and role selectors use fictional identities.

1. Try each renderer in the component playground and save a priority.
2. As the reviewer, request an invoice reply. RubyLLM runs its real tool loop against an in-process scripted transport. Edit and confirm the reply. Refresh the transcript to see the new user turn in the same persisted chat.
3. Switch to the team lead in the same team and queue the reviewed reply. Switch teams to see a separate workspace. The outbox is local.
4. To exercise recovery, select **Fail the first follow-up** before requesting another draft. Confirm it, retry the failed delivery on the card and refresh the transcript.

`Chat` and `Message` use RubyLLM's generated persistence schema. `ReviewCatalog` registers trusted views and handles actions. `ReviewDelivery` verifies chat ownership and commits the receipt with the offline transcript. A live integration needs its own queue and remote-effect recovery.

From this directory, run `RAILS_ENV=test bin/rails db:prepare` and `bin/rails test`. To explore the older customer, ticket and lifecycle examples, run `bin/demo-workbench` from the repository root.
