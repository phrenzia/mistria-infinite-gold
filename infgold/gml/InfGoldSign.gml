// Puts the infinity symbol where the amount of gold would be.

// Hides an amount and draws the symbol in the same place, in the same colours.
function infgold_sign(_text) {
    var _spr = try_string_to_asset("spr_infgold_symbol");
    if (_spr == undefined) { return; }
    var _n = ANCHOR.sprite(_text.parent)
        .set_align(Align.LeftOut, Align.Middle)
        .set_x(_text.x)
        .set_sprite(_spr)
        .set_label("infgold_sign");
    if (_text.lut_info.enabled) {
        if (_text.lut_info.use_day_night_index) { _n.enable_day_night_lut(); }
        else { _n.set_lut(_text.lut_info.sprite, _text.lut_info.index); }
    }
    _text.infgold_done = true;
    _text.set_enabled(false);
}
// The box around the amount, sized for the symbol. The clock's box also holds the essence.
function infgold_hud_width() { return max(15, sprite_font_width(num_display(ARI.get_essence()), "currency")) + 16; }
function infgold_shop_width() { return 15 + 22; }

function infgold_counter(_menu, _text, _width) {
    var _a = _menu.gold_animator;
    infgold_sign(_text);
    _a.width_getter = _width;
    _a.gold_to_add = 0;
    _a.set_gold(ARI.gold, true);                                     // counts from the real amount, so "+120" stays right
    _menu.infgold_done = true;
}
// Every frame: only a few checks unless a window has just opened.
function infgold_signs() {
    var _book = false;
    for (var _i = 0, _n = ANCHOR.open_menus.count(); _i < _n; _i++) {
        var _m = ANCHOR.open_menus.get(_i);
        if (_m.type == Menu.Journal) { _book = true; }
        if (_m[$ "infgold_done"] != undefined || _m[$ "gold_animator"] == undefined) { continue; }
        if (_m.type == Menu.InfoHud) {
            _m.get_size_for_bottom_backplate = infgold_hud_width;
            infgold_counter(_m, _m.currency_text, infgold_hud_width);
        } else if (_m[$ "gold_text"] != undefined) {
            infgold_counter(_m, _m.gold_text, infgold_shop_width);
        }
    }
    if (_book) { infgold_book(); }
}
// The journal: your gold on the inventory page, and "you have / you need" on the quest page.
function infgold_book() {
    static _icon = string_to_asset("spr_ui_journal_inventory_currency_icon"), _have = string(int64(INFGOLD_AMOUNT)) + "/";
    var _reg = ANCHOR.node_registrar;
    for (var _i = ANCHOR.node_count - 1; _i >= 0; _i--) {
        var _t = _reg[| _i];
        if (_t.type != NodeId.Text || _t.marked_for_death || _t[$ "infgold_done"] != undefined) { continue; }
        if (_t.parent != undefined && _t.parent.type == NodeId.Sprite && _t.parent.get_sprite() == _icon) { infgold_sign(_t); continue; }
        if (string_pos(_have, _t.text) == 1) {
            var _need = string_copy(_t.text, string_length(_have) + 1, string_length(_t.text));
            _t.set_text(_need + "/" + _need);
        }
    }
}
// Shops and the animal sale have their own counter: let it show what you just earned.
function infgold_show_income() {
    for (var _i = 0, _n = ANCHOR.open_menus.count(); _i < _n; _i++) {
        var _m = ANCHOR.open_menus.get(_i);
        if (_m.type != Menu.InfoHud && _m[$ "infgold_done"] == true) { _m.gold_animator.set_gold(ARI.gold); }
    }
}
