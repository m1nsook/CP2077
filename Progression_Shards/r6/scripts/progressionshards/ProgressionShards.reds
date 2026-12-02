public class ProgressionShardController extends ScriptableSystem {
    private let m_running: Bool;
    private let m_generation: Int32;
    private let m_loggedReady: Bool;

    private func OnAttach() -> Void {
        this.m_running = true;
        this.m_generation += 1;
        this.m_loggedReady = false;
        this.ScheduleNext();
    }

    private func OnDetach() -> Void {
        this.m_running = false;
        this.m_generation += 1;
    }

    private func ScheduleNext() -> Void {
        if !this.m_running { return; }
        let callback = new M1ProgressionShardTick();
        callback.owner = this;
        callback.generation = this.m_generation;
        GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(callback, 0.25, false);
    }

    public func Tick(generation: Int32) -> Void {
        // A callback queued before detach must not start another polling chain.
        if !this.m_running || NotEquals(generation, this.m_generation) { return; }
        if !this.m_loggedReady {
            this.m_loggedReady = M1Arc_Log("m1nsook.progression-shards", "INFO", "Progression Shard Spawner 1.0.0 initialized; M1 Arc " + M1Arc_Version());
        }
        let game = this.GetGameInstance();
        let player = GetPlayer(game) as PlayerPuppet;
        let ts = GameInstance.GetTransactionSystem(game);

        this.HandleAction("spawn_perk_point", t"Items.PerkPointSkillbook", player, ts);
        this.HandleAction("spawn_cyberware_capacity", t"Items.CWCapacityPermaReward_Legendary", player, ts);
        this.HandleAction("spawn_carry_capacity", t"Items.AirdropPermaReward", player, ts);
        this.HandleAction("spawn_solo_xp", t"Items.BodySkillbook_Strong", player, ts);
        this.HandleAction("spawn_headhunter_xp", t"Items.CoolSkillbook_Strong", player, ts);
        this.HandleAction("spawn_netrunner_xp", t"Items.IntelligenceSkillbook_Strong", player, ts);
        this.HandleAction("spawn_shinobi_xp", t"Items.ReflexSkillbook_Strong", player, ts);
        this.HandleAction("spawn_engineer_xp", t"Items.TechnicalSkillbook_Strong", player, ts);

        this.ScheduleNext();
    }

    private func HandleAction(actionId: String, itemID: TweakDBID, player: ref<PlayerPuppet>, ts: ref<TransactionSystem>) -> Void {
        // Consume once even when the game cannot grant the item, so a failed
        // click is not silently replayed against a later player or save.
        if !M1Arc_ConsumeAction("m1nsook.progression-shards", actionId) { return; }
        if !IsDefined(player) || !IsDefined(ts) {
            M1Arc_Log("m1nsook.progression-shards", "WARNING", "SHARD_NOT_READY: " + actionId + "; player or transaction system unavailable. Retry after loading a save.");
            return;
        }
        if !IsDefined(TweakDBInterface.GetItemRecord(itemID)) {
            M1Arc_Log("m1nsook.progression-shards", "WARNING", "SHARD_RECORD_MISSING: " + actionId + "; item record unavailable in this installation.");
            return;
        }
        if ts.GiveItemByTDBID(player, itemID, 1) {
            // Some progression items are immediately consumed by the game.
            // A successful transaction does not prove a specific stat delta.
            M1Arc_Log("m1nsook.progression-shards", "INFO", "SHARD_GRANTED: " + actionId + "; one item accepted by the transaction system.");
        } else {
            M1Arc_Log("m1nsook.progression-shards", "ERROR", "SHARD_GRANT_FAILED: " + actionId + "; transaction rejected.");
        }
    }
}

public class M1ProgressionShardTick extends DelayCallback {
    public let owner: wref<ProgressionShardController>;
    public let generation: Int32;

    public func Call() -> Void {
        if IsDefined(this.owner) { this.owner.Tick(this.generation); }
    }
}
