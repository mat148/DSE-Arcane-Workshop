-- The Arcane Workshop. Resource charges, three spell-bar powers and a short quest.
local get, set, on = dse.get, dse.set, dse.on
local ability = dse.ui.ability
local power = {
    guard = {action = "shield", cost = 2, success = "armed"},
    forge = {action = "drop_item", cost = 3, success = "placed"},
    aura  = {action = "cast_self", cost = 1, success = "dispatched"}
}
local objectives = {
    "1/3. Raise a ward.",
    "2/3. Forge an Iron Sword.",
    "3/3. Defeat a monster yourself.",
    "Master Smith. Ward +3."
}
local function charge() return get("runes") or 0 end
local function stage() return get("quest") or 1 end

-- The bonus applies only while the sword is worn.
local function strength()
    local gear = dse.equipment() or {}
    local left, right = gear.left_hand, gear.right_hand
    local armed = (left and left.name == "Iron Sword") or (right and right.name == "Iron Sword")
    return 5 + (stage() == 4 and 3 or 0) + (armed and 2 or 0)
end

-- Declare on session.start, then update the same slots. Dredmor draws the
-- native icons, tooltips and selection. The three gold marks show charge.
-- Stock companion spells operate on adjacent tiles and verified player allies.
local function companion()
    for _, a in ipairs(dse.monsters()) do
        if a.owner == "player" and a.name == "Summon Slime" and not a.dead and a.hp > 0 then return a end
    end
end
local function food()
    for _, i in ipairs(dse.inventory()) do
        if i.kind == 5 and i.count >= 2 and i.count < 99 then return i end
    end
end
local function render()
    local duration = get("upgrade") and 20 or 12
    local n, ward = charge(), dse.player().shield
    local a = companion()
    dse.ui.meter("energy", "Runes", n, 3)
    dse.ui.text("goal", objectives[stage()])
    dse.ui.button("upgrade", get("upgrade") and "20-turn ward" or "Extend ward (3)", not get("upgrade") and n == 3)
    dse.ui.button("ally", a and "Mend guardian" or "Summon guardian", not get("busy") and (not a or a.hp < a.max_hp))
    dse.ui.button("food", get("gift") and "Provision claimed" or "Add serving (once)", not get("gift") and food() ~= nil)
    local info = " Runes " .. n .. "/3. Walk to recharge. " .. objectives[stage()]
    if ward then
        info = info .. " Ward " .. ward.strength .. " for " .. ward.turns_left .. " turns."
    end
    ability("guard", {
        name = "Raise Ward", icon = "ward", charges = n, capacity = 3,
        description = "Spend 2 runes. Block up to " .. strength() .. " damage from one hit within " .. duration .. " turns." .. info,
        enabled = not ward and n >= power.guard.cost,
        action = "shield", amount = strength(), turns = duration
    })
    ability("forge", {
        name = "Forge Iron Sword", icon = "forge", charges = n, capacity = 3,
        description = "Spend 3 runes. Forge a sword at your feet. Equip it for +2 ward." .. info,
        enabled = n >= power.forge.cost and dse.can_drop("Iron Sword"),
        action = "drop_item", item = "Iron Sword"
    })
    ability("aura", {
        name = "Rune Aura", icon = "aura", charges = n, capacity = 3,
        description = "Spend 1 rune to cast Radiant Aura without using mana." .. info,
        enabled = n >= power.aura.cost and dse.can_cast("Radiant Aura"),
        action = "cast_self", spell = "Radiant Aura"
    })
end

on("session.start", function()
    set("busy", nil)
    set("notice", nil)
    render()
end)
on("player.moved", function()
    set("runes", math.min(3, charge() + 1))
    render()
end)
on("turn.advanced", render)
on("world.snapshot", render)
on("equipment.changed", render)
on("link.ready", render)
on("link.lost", render)
on("shield.ended", render)

-- An activation is not a receipt. Spend runes only after confirmation.
on("action.result", function(e)
    if e.action == "cast_tile" or e.action == "cast_at" then set("busy", nil) render() end
    local id = e.ability_id
    local p = power[id]
    if not p or e.action ~= p.action then return end
    if e.status == p.success then
        set("runes", math.max(0, charge() - p.cost))
        if id == "guard" and stage() == 1 then set("quest", 2) end
        if id == "forge" and stage() == 2 then set("quest", 3) end
        if id == "forge" then dse.log("Sword placed. Move away and return to pick it up.") end
        dse.log(charge() .. "/3 runes. " .. objectives[stage()])
    elseif e.status == "uncertain" then
        dse.log("Check the game before retrying.")
    end
    render()
end)
on("monster.death", function(e)
    if stage() == 3 and e.damage_seq and e.source and e.source.kind == "player" then
        set("quest", 4)
        dse.log("Master Smith. Your next ward can block up to " .. strength() .. " damage.")
        render()
    end
end)

-- A persistent animated doorway. Placement retries as space becomes available.
for _, id in ipairs({"bright", "dim", "open"}) do
    dse.sprite_png(id, id .. ".png")
end

local function describe()
    local gate = dse.object("gate")
    if gate then
        local p = dse.player()
        local distance = math.max(math.abs(p.x - gate.x), math.abs(p.y - gate.y))
        local hint = gate.solid and "Click to open" or "Click to close"
        if distance > 1 then hint = "Step closer" end
        if distance == 0 then hint = "Step off to close" end
        assert(dse.object_info("gate", "Workshop Gate - " .. hint, 1))
    end
end

local function spawn()
    local old = dse.object("gate")
    if old then return end
    local tiles = dse.open_tiles()
    -- Keep the gate visible beside the hero whenever possible.
    table.sort(tiles, function(a, b) return a.dx > b.dx end)
    for _, t in ipairs(tiles) do
        if math.abs(t.dx) + math.abs(t.dy) == 1 then
            if dse.place_object("gate", t.x, t.y, "bright,dim", 450, true) then
                describe()
                dse.log("Gate at " .. t.x .. ", " .. t.y)
                return
            end
        end
    end
end
dse.on("session.start", function()
    local old = dse.object("gate")
    if old then
        describe()
        dse.log("Gate restored " .. (old.solid and "closed" or "open") .. " after " .. (dse.get("uses") or 0) .. " uses")
    else
        spawn()
    end
end)
dse.on("player.moved", function()
    spawn()
    local gate = dse.object("gate")
    if gate and not gate.solid then describe() end
end)
dse.on("object.used", function(e)
    if e.id ~= "gate" then return end
    local gate = dse.object(e.id)
    local close = not gate.solid
    local ok, reason = dse.place_object(e.id, e.x, e.y, close and "bright,dim" or "open", 450, close)
    if not ok then dse.log(reason) return end
    describe()
    local uses = (dse.get("uses") or 0) + 1
    dse.set("uses", uses)
    dse.log((close and "Closed" or "Opened") .. " gate, use " .. uses)
end)

dse.on("object.enter", function(e)
    dse.log("Gate in reach")
    describe()
end)
dse.on("object.leave", function(e)
    dse.log("Gate out of reach")
    assert(dse.object_info(e.id, "Workshop Gate - Step closer", 1))
end)

-- A single pursuit policy can own a session. Try this demo alone.
dse.pursuit("adaptive")
on("monster.pursuit_step", function(e)
    if not get("detour") then
        set("detour", true)
        dse.log("First pursuit adjustment. Watch how monsters approach the gate.")
    end
end)

on("ui.clicked", function(e)
    if e.id == "upgrade" and charge() == 3 and not get("upgrade") then
        set("upgrade", true)
        set("runes", 0)
        dse.log("Next ward lasts 20 turns. Strength " .. strength())
    elseif e.id == "food" and not get("gift") then
        local i = food()
        if i and dse.adjust_stack(i.container, i.slot, 1) then set("gift", true) end
    elseif e.id == "ally" and not get("busy") then
        local a = companion()
        if a then
            if a.hp < a.max_hp and dse.can_cast_at("Knitting Tissue", a.id)
                and dse.cast_at("Knitting Tissue", a.id) then set("busy", true) end
        else
            for _, t in ipairs(dse.open_tiles()) do
                if dse.can_cast_tile("Summon Slime", t.x, t.y)
                    and dse.cast_tile("Summon Slime", t.x, t.y) then
                    set("busy", true)
                    break
                end
            end
        end
        if not get("busy") then dse.log("No eligible target or tile in range.") end
    end
    render()
end)
