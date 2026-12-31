# Setup

The site is live on GitHub Pages but shows "not set up yet" until you do this.

1. **Create a Supabase project** (free) at https://database.new.
2. **Database:** open SQL Editor, paste all of `supabase/schema.sql`, run it.
3. **Accounts:** under Authentication > Users, add a user for each of you (email and password, auto-confirm on). Under Authentication > Sign In / Providers, turn **off** "Allow new users to sign up".
4. **Players:** in SQL Editor, paste `supabase/add-players.sql`, replace the two emails there, run it. Don't save your emails into this repo.
5. **Anthropic key:** at https://platform.claude.com create an API key and add credit. This is billed separately from a Claude subscription. Consider setting a low spend limit.
6. **Secret:** in Supabase, Edge Functions > Secrets, add `ANTHROPIC_API_KEY` with that key.
7. **Reader:** Edge Functions > Deploy a new function > Via Editor. Name it `read-score`, paste `supabase/read-score.ts`, deploy.
8. **Connect the site:** in Settings > API Keys copy the **publishable** key (not a secret key). Put it and your project URL (`https://xxxx.supabase.co`) in `config.js` and commit.

## If something fails

- Reading a screenshot says it couldn't: check the function's Logs. A 401 means turning off "Verify JWT" on the function (it checks the sign-in itself). A Claude API error is usually the key or no credit. You can always type the score.
- Scores stop loading after a long break: free Supabase projects pause after a week unused. Restore it in the dashboard.
