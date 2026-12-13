class GameEventsMutator extends Mutator;

var GameEventsConfig Config;
var GameEventsManager Manager;
var GameEventsMessagingSpectator MessagingSpectator;
var string PugId;

function PreBeginPlay() {
    local string url;
    local int optionsStart;
    // local bool bIsTournament;

    super.PreBeginPlay();

    Config = new class'GameEventsConfig'();
    Config.SaveConfig();

    // The PUG id travels in the level URL (...?PugId=<id>), because class defaults and the ini don't survive ServerTravel.
    // GetLocalURL() is "host/Map.unr?opt=..?opt=.."; ParseOption only works on a string that starts at the first "?".
    url = Level.GetLocalURL();
    optionsStart = InStr(url, "?");
    if (optionsStart >= 0) {
        PugId = Level.Game.ParseOption(Mid(url, optionsStart), "PugId");
    } else {
        PugId = "";
    }

    // bIsTournament = DeathMatchPlus(Level.Game).Default.bTournament;
    PrintHello();
    // Log("++ [GameEndPublisher] Is Tournament ? "$bIsTournament);
    if (Config.bEnabled)
    {
        Manager = Level.Spawn(class'GameEventsManager', Self, 'EndGame');
        Manager.Setup(Config, PugId);

        MessagingSpectator = Level.Game.Spawn(class'GameEventsMessagingSpectator', Manager);
        // Level.Game.RegisterMessageMutator(MessagingSpectator);
        if (Manager != None && MessagingSpectator != None)
        {
            Log(Self$" Initialized!", class.Name);
        }
    }
}

function PrintHello() {
    Log("");
    Log(" :============================================================:");
    Log(" :    GameEventsMutator v0.3.2-alpha PugId-20261213");
    Log(" :");
    Log(" :       ***  SETTINGS  ***");
    Log(" : bEnabled                            = " $ string(Config.bEnabled));
    Log(" : Debug                               = " $ string(Config.Debug));
    Log(" : Host                                = " $ Config.Host);
    Log(" : Port                                = " $ string(Config.Port));
    Log(" : Path                                = " $ Config.Path);
    Log(" : PasswordHeaderName                  = " $ Config.PasswordHeaderName);
    Log(" : Password                            = " $ Config.Password);
    Log(" : WaitingPlayersIntervalInSecs        = " $ string(Config.WaitingPlayersIntervalInSecs));
    Log(" : WaitingPlayersIntervalInSecsExpired = " $ string(Config.WaitingPlayersIntervalInSecsExpired));
    Log(" : TeamInfoJson                        = " $ Config.TeamInfoJson);
    Log(" : PlayerInfoJson                      = " $ Config.PlayerInfoJson);
    Log(" : PugId (from level URL)              = " $ PugId);
    Log(" :============================================================:");
    Log("");
    // Only the parsed id is logged: the level URL can carry other options (game password, admin settings).
    Log("++ [GameEventsPublisher] PugId=" $ PugId);
}

defaultproperties
{
      Config=None
      Manager=None
      MessagingSpectator=None
      PugId=""
}
