# BUSINESS EMPIRE — Godot 4 prototype

This is the native Godot 4 game project. The root-level web prototype remains separate.

## Open locally
1. Install Godot 4.x: https://godotengine.org/download/
2. Import `godot/project.godot` in Godot Project Manager.
3. Run the project (F6/F5).

## Current playable slice
- A branded start screen lets players continue an existing local save or create a new company with a chosen name; starting over asks for confirmation before replacing the current save.
- Isometric 6×6 city grid with paved perimeter streets, landscaping, street lamps and tap-to-build plots.
- The construction panel identifies the selected plot by number, row and position, and updates its occupancy/building type immediately after placement.
- A first-company onboarding checklist tracks five starter milestones—shop, factory, raw-material supply, first employee and first completed day—and highlights the next objective.
- District scenery now includes a distant city skyline with lit windows, animated street lamps, broken road center markings, and varied trees, benches and flower beds on vacant plots.
- Storefront signs display the player's company name; slow drifting clouds and a passing bird flock add ambient motion behind the city.
- Building facades include windows and doors; factory chimneys animate smoke while operating.
- Build shops, warehouses, factories and offices.
- Choose between local, regional and international suppliers for 25 units of raw material. Each has a different price, base delivery time and chance of a one-day delay.
- Base storage holds 25 raw-material units; each warehouse adds 50 units of capacity. One supplier order can be in transit at a time.
- Hire workers for a $700 one-time fee and $50 daily wage.
- Select among three production recipes: basic cosmetics, premium skincare and gift sets. Each recipe consumes a different amount of raw material and has its own suggested retail price.
- Upgrade all owned factories up to three levels. Each level increases production capacity by 25% and adds $40 daily maintenance per factory; upgrade cost scales with level and factory count.
- Set a company brand name; the brand and production settings persist across saves.
- Factories consume raw materials and create finished goods.
- Shops sell finished goods; revenue is based on units sold.
- Daily turn advances cash, operating costs, reputation and a dynamic market.
- Market reference price changes with customer demand, competitor pressure and daily variation.
- Set your own retail price; prices above the market reference can reduce sales volume, while lower prices can attract more buyers.
- Launch a three-day marketing campaign for $300 to temporarily boost demand.
- Three simulated rival retailers adjust their prices and market shares each day; their prices influence your potential sales volume.
- Expand to eight city markets across Ukraine, Poland, Germany, China and the United States: Odesa, Kyiv, Warsaw, Berlin, Shanghai, Shenzhen, New York and Los Angeles. Each market has an unlock fee, local demand profile, reference price and tax rate; sales are taxed in the selected market.
- Export 10 units of finished goods to an unlocked international market. Freight cost and travel time depend on destination; the export payout is credited on arrival after local market tax. One export shipment can be active at a time and persists across saves.
- Import 25 raw-material units from China by choosing among three suppliers with different prices, freight, delivery times, delay risks and material quality. Orders include 10% customs duty; signing an $800 supplier contract reduces goods cost by 15%. Material quality affects factory output. Incoming imports reserve warehouse capacity and persist across saves.
- Cash, inventory, staff, day and buildings persist locally using ConfigFile.

## Current balancing rules (prototype values)
- Factory capacity: 5 units/day plus 2 per worker, per factory.
- Shop sales capacity: 8 units/day plus 1 per worker, per shop.
- Selling price: $75/unit.
- Starting cash: $10,000.

## Next milestones
- Replace vector placeholder structures with illustrated isometric sprites and animated workers/vehicles.
- Add supplier contracts, shipment tracking, multiple simultaneous deliveries and international trade routes.
- Expand rival businesses with locations, inventory, product categories and more detailed market-share competition.
- Add machinery upgrades and production recipes.
- Add responsive portrait/landscape mobile UI and touch camera controls.
- Add persistent independent market conditions, country-specific business permits, branches, cross-border logistics and export systems.

## iOS
An installable signed iOS app requires Godot export templates and Apple's Xcode/signing workflow. The project is currently a source prototype, not an App Store build.


### Independent city market economies

Each unlocked city now retains its own market price, demand, competition pressure, player price, active advertising days, rival prices and rival market shares. Switching between cities restores that city's saved market conditions instead of resetting them to its starting values. Existing saves are migrated using the currently selected market values.


### Mobile layout

The Godot interface switches to a portrait-first vertical layout on tall/narrow screens. The isometric map stays above the management controls, the controls are vertically scrollable, and the business indicators reflow into a compact two-column grid. Landscape screens retain the side-by-side map and control panel.


### City retail branches

Build at least one shop on the isometric map to unlock branch expansion. Open a store in each unlocked city for $2,500; each branch has its own stock (capacity 50 units), up to five local sales staff, and daily operating costs. Transfer goods from the central finished-goods inventory in batches of 10. Branches sell only from their own inventory, and their stock and staffing persist independently by city.


### Owned fleet and intercity branch logistics

Open branches in two unlocked cities to unlock intercity stock transfers. Purchase a delivery truck for $3,500 and hire a driver for $500 per person; each truck needs one driver. Trucks cost $35/day to maintain and drivers earn $50/day. A dispatch can carry up to 10 units per truck, limited by the source stock and the destination branch's 50-unit capacity. Freight scales with shipment size and destination country; travel time follows the route. One intercity shipment can be active at a time. Goods are deducted at dispatch, freight is paid immediately, and stock is credited automatically on arrival. Fleet, staff and shipment state persist in local saves.

### Building visuals

- Retail shops have striped awnings and lit display windows.
- Warehouses show roller doors, stacked cargo and a moving pallet mover.
- Offices use multi-floor window details.
- Factories have industrial panels, chimney smoke and a blinking safety light.
- These are drawn directly in the isometric world and animate without external image assets.
- Brand reputation now slightly improves or reduces daily branch sales conversion, capped to avoid runaway effects.
- Factory output for the latest completed in-game day is shown in production status; active production animates cartons on the factory conveyor.

### Specialist staff

- General employees increase factory batch capacity.
- Technicians cost $900 to hire and $70 per day; each adds three production batches per factory per day.
- Sales managers cost $800 to hire and $60 per day; each adds two units of daily sales capacity to an open city branch.
- Specialist counts are saved with the company and restored when the game is loaded.

### Financial reporting

- The operations panel shows the latest completed day's gross sales, tax, operating expenses and net operating result.
- Lifetime totals accumulate gross sales, tax, operating expenses and net operating result across game days.
- Financial totals are saved and restored with the company save.
- Operating results include building upkeep, payroll, fleet upkeep, branch upkeep and the selected market's sales tax. Separate trade cashflows are recorded by their own shipment systems.

### Bank loans

- The bank offers one active loan at a time: $5,000 or $15,000.
- Each loan has a fixed 12% total interest charge and a 20 in-game-day repayment term.
- Repayments are automatically charged daily and included in the daily financial expense report.
- The outstanding balance and repayment schedule persist in the save file; a new loan is unavailable until the current one is fully repaid.

### Land expansion

- The starting company owns 36 isometric plots arranged in a 6×6 grid.
- The player can purchase additional rows of six plots, expanding the map up to 60 plots (10×6).
- Expansion prices by row: $8,000, $14,000, $22,000 and $32,000.
- Existing building positions are preserved; new land capacity and ownership are saved with the game.

### Product-specific production lines

- Each recipe (basic cosmetics, premium skincare and gift sets) has its own upgrade level from 0 to 3.
- Upgrading a line costs $2,500 × (current level + 1) × the number of factories.
- Each level increases daily batch capacity for that product by 15%; the bonus applies only while that recipe is selected.
- Product-line levels are saved independently and remain compatible with existing saves.

### Product cost accounting

- Each recipe has a per-unit processing overhead: $8 for basic cosmetics, $14 for premium skincare and $20 for gift sets.
- The game tracks a weighted average acquisition cost for raw materials, including supplier freight and customs for China imports.
- Production expenses include the actual material consumption and processing overhead for completed batches.
- The selected product line shows estimated unit cost and unit margin against the current selling price.
- Domestic and China shipments retain separate pending acquisition costs, and the weighted average is saved with the game.

### Automatic raw-material procurement

- Toggle automatic procurement from the supplier section.
- When enabled, the company orders a 25-unit domestic batch once available raw materials fall to 8 units or fewer.
- The system uses the regional supplier by default, respects cash, warehouse capacity and existing deliveries, and applies normal delivery time and delay chance.
- The setting and pending order are preserved in the save.

### Automatic retail branch replenishment

- Each city branch has its own automatic replenishment toggle.
- At the end of a day, an enabled open branch receives 10 units from central finished-goods stock when its stock is 10 units or fewer.
- Replenishment respects the 50-unit branch capacity and requires 10 available central units.
- The setting is stored separately for each city and persists in the save.
- All enabled cities are processed every day, not just the currently selected city; the central warehouse stock is shared and consumed in city-list order.
- Manually changing the selling price switches that city's pricing strategy back to manual mode.

### City-specific automatic pricing

- Choose manual pricing, match the local market reference price, undercut the average rival price by $5, or position the product at a $5 premium over the higher of market and rival-average prices.
- Automatic strategies recalculate the selling price at the start of each in-game day before branch sales.
- Each city remembers its own pricing strategy and the strategy is preserved in the save; manual pricing remains the default for existing saves.

### Multi-city retail simulation

- Every unlocked city with an open branch now completes its own retail sales each in-game day, whether or not it is currently selected in the interface.
- Each branch uses its own saved market price, demand, rival prices, reputation conversion factor, and city tax rate.
- Branch stock and local seller wages are accounted for independently; all branch revenue and taxes are consolidated into the daily financial report.
- Each active city's market and competitor conditions evolve daily and are saved separately. The currently selected city is restored after the network simulation.
- Daily retail sales are handled by a shared city-sales routine, and automatic branch replenishment runs after sales so a low-stock store can refill from central inventory for the following day.
- The retail network panel summarizes all open branches, total local stock, sellers, daily branch maintenance, and which cities have automatic replenishment enabled.
- Each branch keeps its own last-day sales, revenue, tax, and operating result plus cumulative units sold, revenue, tax, and profit; the network panel displays current sales and branch operating result alongside lifetime revenue.

- The in-game HUD uses color-accented KPI cards for capital, stock, reputation, team, assets, deliveries and market conditions, plus a prominent live day indicator; the layout adapts card density and typography to mobile screens.

- Plot interaction highlights the tile under the mouse, outlines the selected plot, and displays its plot number. Selecting an occupied plot reports the building type and its baseline daily income and maintenance cost; touch selection remains supported on mobile.

- The isometric district reacts to the latest completed business day: customer sprites animate around shops when sales occur, warehouse beacons pulse while goods are in transit, factory conveyors reflect daily output, and office lights add subtle activity to company headquarters.

- Each retail branch tracks customer satisfaction independently. Fair pricing and reliable stock improve loyalty; high prices and stockouts reduce it. Loyalty modifies daily sales potential, appears in the network dashboard, and is saved per city. Competitor market-share movement also responds to how each rival's price compares with the company's offer.

- Retail markets cycle through spring, summer, autumn and winter. Seasonal demand modifiers affect branch sales, and seasonal price pressure feeds into each city's daily market-price movement. City cycles are offset, so markets can experience different seasons at the same time; the season is shown in the city status panel.

- Product quality is calculated from incoming raw-material quality and the selected production-line upgrade level. It is shown in the production panel, modifies retail sales conversion, and influences branch customer satisfaction over time.

- Rival companies now develop an independent brand-strength score per city. Brand strength evolves with pricing and local demand, affects competitor market share and the player's retail conversion, and is saved with each city's market state. The competitor panel displays price, share and brand strength.

- Customer demand is split into budget, mainstream and premium segments for each city. Retail sales now depend on how well the current selling price and product quality fit that mix; the market panel shows the segment shares. Segment data is stored per city and persists across saves.

- Owned brand awareness is tracked from 0–100 and contributes to retail sales conversion. A dedicated $1,200 brand campaign runs for five in-game days, immediately boosts awareness and increases it further each day. Campaign state and awareness persist in the save.

- Each product recipe has its own research track (0–3). Research costs $1,800 × the next level and permanently adds 6 product-quality points per level, improving sales conversion and premium-segment fit. Research levels are saved independently for basic cosmetics, premium skincare and gift sets.

- Finished inventory is tracked separately for basic cosmetics, premium skincare and gift sets. Production adds units to the selected product; each city branch keeps separate shelves for each product; stocking a branch transfers ten units of the selected SKU. Branch sales and automatic replenishment operate on the selected product, and the stock panel displays the central product mix. Existing saves migrate legacy inventory into basic cosmetics.

- Retail branches sell all stocked product types simultaneously each day. Each branch stores independent prices for basic cosmetics, premium skincare and gift sets; the price controls edit the currently selected product in the selected city. Sales, revenue and lifetime unit/revenue totals are recorded per SKU and aggregated for branch and company reporting. Automatic branch replenishment checks every product independently while respecting the shared 50-unit shelf capacity.

- Intercity branch shipments now move the currently selected product SKU, not an undifferentiated stock count. The destination branch receives the same SKU on arrival, and the shipment's product type is saved so an in-transit delivery survives loading a save. Daily sales activity now reflects the actual completed retail simulation.

- Retail demand is evaluated independently for each product SKU: each item's own selling price is compared with the city market and rival average, and its own product quality and customer-segment fit are applied. This avoids one selected product's price or research level affecting the sales calculation of another SKU.
