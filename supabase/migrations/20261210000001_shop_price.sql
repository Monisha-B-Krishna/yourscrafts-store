-- ---------------------------------------------------------------------------
-- Shop price: what a customer pays right now, including running deals.
--
-- products.effective_price only knows the sale price, so the shop's price
-- filter and "price low/high" sort ignored deals. shop_price is the lowest of
-- price, sale price and the current deal price, the same rule the website uses
-- (effectivePrice in src/lib/pricing.ts). It is exposed to the API as
-- products.shop_price, so the shop can filter and sort by it.
-- ---------------------------------------------------------------------------

create or replace function public.shop_price(p public.products)
returns integer
language sql
stable
set search_path = ''
as $$
  -- least() skips nulls: no sale price or no deal simply doesn't count.
  select least(p.price, p.sale_price, public.deal_price(p));
$$;

grant execute on function public.shop_price(public.products) to anon, authenticated, service_role;
