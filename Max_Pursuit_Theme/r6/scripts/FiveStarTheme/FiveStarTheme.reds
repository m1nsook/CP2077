module FiveStarTheme

import Audioware.*
import Codeware.Localization.PlayerGender

public class FiveStarThemeReadyCallback extends DelayCallback {
    public let controller: wref<FiveStarThemeSystem>;
    public let generation: Int32;

    public func Call() -> Void {
        if IsDefined(this.controller) {
            this.controller.Reconcile(this.generation);
        };
    }
}

public class FiveStarThemeSystem extends ScriptableSystem {
    private let theme: ref<DynamicSoundEvent>;
    private let generation: Int32;
    private let attached: Bool;
    private let dead: Bool;
    private let audioHeatOverridden: Bool;

    public static func Get(game: GameInstance) -> ref<FiveStarThemeSystem> {
        return GameInstance.GetScriptableSystemsContainer(game).Get(n"FiveStarTheme.FiveStarThemeSystem") as FiveStarThemeSystem;
    }

    private final func OnPlayerAttach(request: ref<PlayerAttachRequest>) -> Void {
        let cb: ref<FiveStarThemeReadyCallback>;
        this.attached = true;
        this.dead = false;
        this.generation += 1;
        this.StopTheme(false, EPreventionHeatStage.Heat_0, 0.0);
        cb = new FiveStarThemeReadyCallback();
        cb.controller = this;
        cb.generation = this.generation;
        GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(cb, 1.0, false);
        FTLog("[FiveStarTheme] v1.0.0 attached; initial heat check scheduled");
    }

    private final func OnPlayerDetach(request: ref<PlayerDetachRequest>) -> Void {
        this.Cleanup();
    }

    private func OnDetach() -> Void {
        this.Cleanup();
    }

    private func Cleanup() -> Void {
        this.generation += 1;
        this.attached = false;
        this.dead = false;
        this.StopTheme(false, EPreventionHeatStage.Heat_0, 0.0);
    }

    public func Reconcile(generation: Int32) -> Void {
        let prevention: ref<PreventionSystem>;
        if generation != this.generation || !this.attached || this.dead {
            return;
        };
        prevention = GameInstance.GetScriptableSystemsContainer(this.GetGameInstance()).Get(n"PreventionSystem") as PreventionSystem;
        if IsDefined(prevention) {
            this.HeatChanged(prevention.GetHeatStage());
        } else {
            FTLog("[FiveStarTheme] PreventionSystem unavailable; vanilla retained");
        };
    }

    public func HeatChanged(heat: EPreventionHeatStage) -> Void {
        let player: ref<PlayerPuppet>;
        let audio: ref<AudioSystemExt>;
        let settings: ref<AudioSettingsExt>;
        if !this.attached || this.dead {
            return;
        };
        FTLog(s"[FiveStarTheme] heat=\(EnumInt(heat)) active=\(IsDefined(this.theme))");
        if NotEquals(heat, EPreventionHeatStage.Heat_5) {
            this.StopTheme(true, heat, 2.0);
            return;
        };
        if IsDefined(this.theme) {
            // Vanilla can register heat again even when the enum is unchanged.
            this.SuppressNativePursuit();
            return;
        };
        player = GetPlayer(this.GetGameInstance());
        if !IsDefined(player) || player.IsDead() {
            return;
        };
        audio = GameInstance.GetAudioSystemExt(this.GetGameInstance());
        if !IsDefined(audio) || audio.Duration(n"m1nsook_fivestar_theme", LocaleExt.English, PlayerGender.Default, true) <= 0.0 {
            FTLog("[FiveStarTheme] Audio unavailable; vanilla retained");
            return;
        };
        settings = new AudioSettingsExt();
        settings.startPosition = 0.0;
        settings.loop = true;
        settings.volume = 0.40;
        settings.region = new AudioRegion();
        settings.region.starts = 0.863;
        settings.region.ends = 63.363;
        settings.affectedByTimeDilation = false;
        settings.fadeIn = LinearTween.Immediate(1.5);
        this.theme = DynamicSoundEvent.Create(n"m1nsook_fivestar_theme", settings);
        if !IsDefined(this.theme) {
            FTLog("[FiveStarTheme] Cannot create event; vanilla retained");
            return;
        };
        // Set only the audio engine's heat, not the gameplay prevention system.
        this.SuppressNativePursuit();
        player.QueueEvent(this.theme);
        FTLog("[FiveStarTheme] START requested: gain=0.40; intro=0; loop=0.863..63.363; crossfade=1.5s");
    }

    private func SuppressNativePursuit() -> Void {
        let audio: ref<AudioSystem> = GameInstance.GetAudioSystem(this.GetGameInstance());
        if !IsDefined(audio) {
            return;
        };
        audio.RegisterPreventionHeatStage(Cast<Uint8>(0));
        this.audioHeatOverridden = true;
        FTLog("[FiveStarTheme] native audio heat set to 0 (gameplay heat unchanged)");
    }

    private func StopTheme(restore: Bool, heat: EPreventionHeatStage, fade: Float) -> Void {
        let audio: ref<AudioSystem>;
        if IsDefined(this.theme) {
            this.theme.Stop(LinearTween.Immediate(fade));
            this.theme = null;
            FTLog("[FiveStarTheme] STOP requested");
        };
        if !this.audioHeatOverridden {
            return;
        };
        this.audioHeatOverridden = false;
        // On live de-escalation notify the native audio controller of the real heat.
        // On death or detach leave the audio heat at zero; vanilla owns the next session.
        if restore {
            audio = GameInstance.GetAudioSystem(this.GetGameInstance());
            if IsDefined(audio) {
                audio.RegisterPreventionHeatStage(Cast<Uint8>(EnumInt(heat)));
                FTLog(s"[FiveStarTheme] native audio heat restored to \(EnumInt(heat))");
            };
        };
    }

    public func PlayerDied() -> Void {
        this.dead = true;
        this.generation += 1;
        this.StopTheme(false, EPreventionHeatStage.Heat_0, 0.0);
    }
}

@wrapMethod(PreventionSystem)
private final func OnHeatChanged(previousHeat: EPreventionHeatStage) -> Void {
    wrappedMethod(previousHeat);
    let controller: ref<FiveStarThemeSystem> = FiveStarThemeSystem.Get(this.GetGame());
    if IsDefined(controller) {
        controller.HeatChanged(this.GetHeatStage());
    };
}

@wrapMethod(PlayerPuppet)
protected cb func OnDeath(evt: ref<gameDeathEvent>) -> Bool {
    let controller: ref<FiveStarThemeSystem> = FiveStarThemeSystem.Get(this.GetGame());
    if IsDefined(controller) {
        controller.PlayerDied();
    };
    return wrappedMethod(evt);
}
