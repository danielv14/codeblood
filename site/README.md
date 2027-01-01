# The site

One page and a 404, built by a small program in Blood with its package `html`. There is no JavaScript. Cloudflare Workers serves the files in `dist` as they are, with no code of ours running there.

```
./build.sh                  puts the site in dist
npx wrangler dev            shows what is in dist on this computer, as Cloudflare would
npx wrangler deploy         puts what is in dist on codeblood.wernberg.dev
```

Before `deploy`, set `CLOUDFLARE_ACCOUNT_ID` to the account that has the domain. Then it can't end up in another one that the computer is logged in to.

It needs Blood 0.0.30 and Clang, as the app does.

- `words.blood` has all that the page says, also the name of the command and the address of the repository.
- `blood.blood` draws the cells and the tube that fills as the page is read.
- `page.blood` puts it together, and `public/site.css` is how it looks. The colours are those in the app's `app/show/look/theme.blood`.
- `public/img` has each picture four times: dark and light, and both in a smaller size too. They come from the app itself, with `--shots`, in the themes `own` and `latte`. They show an open repository and nothing of ours, since anybody can see them.
