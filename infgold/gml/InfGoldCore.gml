// Paying is free, earning is real.
//
// The game keeps two numbers: the gold you carry, and all the gold you've ever earned. Achievements and
// letters look at the second one, and this mod never touches it. For the first one, every "can you afford
// this?" gets a very large answer, paying takes nothing away, and what you earn is still added as usual.
// So the save always holds a real, ordinary amount: what you had plus what you earned since.

// Setting in mod_data/infgold/infgold.json
function infgold_on() {
    var _rt = infgold_rt();
    if (_rt.on == undefined) {
        var _c = { infinite_gold: mmapi_config_bool(mmapi_config_read_valid(INFGOLD_NAME, 1), "infinite_gold", true) };
        mmapi_config_write(INFGOLD_NAME, 1, _c);
        _rt.on = _c.infinite_gold;
    }
    return _rt.on;
}

// Runs until it has been done once for the current player; loading a save makes a new player.
function infgold_attach() {
    if (ARI[$ "infgold_base_modify"] == undefined) {
        ARI.infgold_base_modify = ARI.modify_gold;
        ARI.get_gold = infgold_get;
        ARI.modify_gold = infgold_modify;
    }
    // conversations read the gold through their own list of facts, refreshed by this function
    if (T2R != undefined && T2R[$ "infgold_base_update"] == undefined) {
        T2R.infgold_base_update = T2R.update;
        T2R.update = infgold_facts;
    }
}
// In these, "self" is the player.
function infgold_get() { return INFGOLD_AMOUNT; }
function infgold_modify(_amount) {
    if (_amount >= 0) {
        self.infgold_base_modify(_amount);
        infgold_show_income();
        return;
    }
    TANGO.play("SoundEffects/Inventory/StorePurchase");
    refresh_achievements([Requirement.EarnedGold]);                  // the game also checks this whenever you pay
}
function infgold_facts() {
    self.infgold_base_update();
    t2_write_world_fact("gold", INFGOLD_AMOUNT);
}
// Just before the game writes a save: put the real amount back wherever the game noted the large one.
function infgold_on_saving(_ctx) {
    if (!infgold_on() || ARI == undefined) { return; }
    var _l = GAME_STATS[$ "end_of_day_balance"];
    if (is_array(_l)) {
        for (var _i = array_length(_l) - 1; _i >= 0; _i--) { if (_l[_i][$ "balance"] == INFGOLD_AMOUNT) { _l[_i].balance = ARI.gold; } }
    }
    t2_write_world_fact("gold", ARI.gold);
}

function infgold_tick() {
    if (!instance_exists(Game) || ARI == undefined || !infgold_on()) { return; }
    infgold_attach();
    infgold_signs();
}
