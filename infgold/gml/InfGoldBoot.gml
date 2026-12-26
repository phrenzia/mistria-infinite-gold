// Mistria Infinite Gold - boot. Only declarations and registrations run here; the game is still loading.

#macro INFGOLD_VERSION "0.1.0"
#macro INFGOLD_NAME "infgold"
#macro INFGOLD_AMOUNT 999999999

function infgold_rt() {
    if (global[$ "__infgold"] == undefined) { global.__infgold = { registered: false, on: undefined }; }
    return global.__infgold;
}
function infgold_register_callbacks() {
    var _rt = infgold_rt();
    if (_rt.registered) { return; }
    _rt.registered = true;
    mmapi_on("save.game_saving", infgold_on_saving);
    mmapi_register(infgold_tick);
}

mmapi_mod_declare(INFGOLD_NAME, INFGOLD_VERSION);
infgold_register_callbacks();
