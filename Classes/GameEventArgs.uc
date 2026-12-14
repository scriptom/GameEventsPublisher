class GameEventArgs extends Object;

var String Name;
var int InstigatorId;
var int CapturedFlagTeam;
var GameEventsPlayerInfo CaptureScorer;
var String IP;
var String GameType;
var String Map;
var String GamePassword;
var int TimeSeconds;
var int GoalTeamScore;
var int TimeLimit;
var int FragLimit;
var int MaxPlayers;
var int NumPlayers;
var int RemainingTime;
var byte MaxTeams;
var String Pauser;
var String PugId;
// var bool PlayersReady;
var bool MatchStarted;
var bool MatchEnded;
var GameEventsTeamInfo Teams[4];
var GameEventsPlayerInfo Players[32];
var GameEventsPlayerInfo Spectators[6];

function GameEventsPlayerInfo GetPlayer(int index) {
    return Players[index];
}

// Capture identity comes from CTFMessage's scorer PRI, not the filtered Players array.
function SetCaptureScorer(LevelInfo gameLevel, PlayerReplicationInfo scorerPRI, CTFFlag capturedFlag) {
    local Pawn p;
    local PlayerPawn scorerPawn;

    CapturedFlagTeam = -1;
    if (capturedFlag != None)
        CapturedFlagTeam = capturedFlag.Team;

    if (scorerPRI == None || CapturedFlagTeam < 0 || CapturedFlagTeam > 1
        || scorerPRI.Team > 1 || scorerPRI.Team == CapturedFlagTeam
        || scorerPRI.PlayerID < 0 || scorerPRI.PlayerName == "")
        return;

    CaptureScorer = new class'GameEventsPlayerInfo'();
    CaptureScorer.Id = scorerPRI.PlayerID;
    CaptureScorer.Name = scorerPRI.PlayerName;
    CaptureScorer.Team = scorerPRI.Team;

    // PRI is normally owned by its PlayerPawn. Fall back to exact object identity,
    // never the array index, name, or a different pawn with a recycled PlayerID.
    scorerPawn = PlayerPawn(scorerPRI.Owner);
    if (scorerPawn == None || scorerPawn.PlayerReplicationInfo != scorerPRI) {
        scorerPawn = None;
        foreach gameLevel.AllActors(class'Pawn', p) {
            if (PlayerPawn(p) != None && p.PlayerReplicationInfo == scorerPRI) {
                scorerPawn = PlayerPawn(p);
                break;
            }
        }
    }
    if (scorerPawn != None)
        CaptureScorer.Password = scorerPawn.Password;
}

function string ConvertToJson(String teamInfoJson, String playerInfoJson) {
    local class<GameEventsPublisherHelper> helper;
    local string str;
    local int i;

    local string teamStr;
    local string teamsStr;
    local GameEventsTeamInfo teamInfo;

    local string playerStr;
    local string playersStr;
    local GameEventsPlayerInfo playerInfo;

    helper = class'GameEventsPublisherHelper';

    str = str$"\"Name\":"$helper.static.WrapIntoJsonString(Name);
    str = str$",\"InstigatorId\":"$InstigatorId;
    if (Name == "FLAGCAPTURE") {
        str = str$",\"CapturedFlagTeam\":"$CapturedFlagTeam;
        if (CaptureScorer == None) {
            str = str$",\"CaptureScorer\":null";
        } else {
            str = str$",\"CaptureScorer\": {"$helper.static.CreateJsonPairAsInt("Id", CaptureScorer.Id)
                $","$helper.static.CreateJsonPairAsString("Name", CaptureScorer.Name)
                $","$helper.static.CreateJsonPairAsInt("Team", CaptureScorer.Team)
                $","$helper.static.CreateJsonPairAsString("Password", CaptureScorer.Password)$"}";
        }
    }
    str = str$",\"IP\":"$helper.static.WrapIntoJsonString(IP);
    str = str$",\"GameType\":"$helper.static.WrapIntoJsonString(GameType);
    str = str$",\"Map\":"$helper.static.WrapIntoJsonString(Map);
    str = str$",\"GamePassword\":"$helper.static.WrapIntoJsonString(GamePassword);
    str = str$",\"TimeSeconds\":"$TimeSeconds;
    str = str$",\"TimeLimit\":"$TimeLimit;
    str = str$",\"FragLimit\":"$FragLimit;
    str = str$",\"RemainingTime\":"$RemainingTime;
    str = str$",\"GoalTeamScore\":"$GoalTeamScore;
    str = str$",\"MaxPlayers\":"$MaxPlayers;
    str = str$",\"NumPlayers\":"$NumPlayers;
    str = str$",\"MaxTeams\":"$MaxTeams;
    str = str$",\"Pauser\":"$helper.static.WrapIntoJsonString(Pauser);
    str = str$",\"PugId\":"$helper.static.WrapIntoJsonString(PugId);
    // str = str$",\"PlayersReady\":"$helper.static.ConvertIntoJsonBool(PlayersReady);
    str = str$",\"MatchStarted\":"$helper.static.ConvertIntoJsonBool(MatchStarted);
    str = str$",\"MatchEnded\":"$helper.static.ConvertIntoJsonBool(MatchEnded);

    for (i = 0; i < MaxTeams; i++) {
        teamInfo = Teams[i];
        teamStr = teamInfoJson;
        teamStr = helper.static.Replace(teamStr, "%Index%", helper.static.CreateJsonPairAsInt("Index", teamInfo.Index));
        teamStr = helper.static.Replace(teamStr, "%Name%", helper.static.CreateJsonPairAsString("Name", teamInfo.Name));
        teamStr = helper.static.Replace(teamStr, "%Score%", helper.static.CreateJsonPairAsInt("Score", teamInfo.Score));
        teamsStr = teamsStr$Helper.static.WrapIntoJsonString(teamInfo.Name)$": {"$teamStr$"},";
    }
    teamsStr = "\"Teams\": {"$Mid(teamsStr, 0, Len(teamsStr)-1)$"}";

    for (i = 0; i < NumPlayers; i++) {
        playerInfo = GetPlayer(i);
        playerStr = playerInfoJson;
        playerStr = helper.static.Replace(playerStr, "%Id%", helper.static.CreateJsonPairAsInt("Id", playerInfo.Id));
        playerStr = helper.static.Replace(playerStr, "%Index%", helper.static.CreateJsonPairAsInt("Index", playerInfo.Index));
        playerStr = helper.static.Replace(playerStr, "%Name%", helper.static.CreateJsonPairAsString("Name", playerInfo.Name));
        playerStr = helper.static.Replace(playerStr, "%Password%", helper.static.CreateJsonPairAsString("Password", playerInfo.Password));
        playerStr = helper.static.Replace(playerStr, "%Team%", helper.static.CreateJsonPairAsInt("Team", playerInfo.Team));
        playerStr = helper.static.Replace(playerStr, "%Ready%", helper.static.CreateJsonPairAsBool("Ready", playerInfo.Ready));
        playerStr = helper.static.Replace(playerStr, "%Score%", helper.static.CreateJsonPairAsInt("Score", playerInfo.Score));
        playerStr = helper.static.Replace(playerStr, "%DieCount%", helper.static.CreateJsonPairAsInt("DieCount", playerInfo.DieCount));
        playerStr = helper.static.Replace(playerStr, "%KillCount%", helper.static.CreateJsonPairAsInt("KillCount", playerInfo.KillCount));
        playerStr = helper.static.Replace(playerStr, "%Spree%", helper.static.CreateJsonPairAsInt("Spree", playerInfo.Spree));
        playersStr = playersStr$"{"$playerStr$"},";
    }
    playersStr = "\"Players\": ["$Mid(playersStr, 0, Len(playersStr)-1)$"]";

    str = "{"$str$","$teamsStr$", "$playersStr$"}";
    return str;
}

// Creator
static function GameEventArgs Create(LevelInfo Level, Name stateName, int instigatorId) {
    local GameEventArgs arg;
    local TournamentGameReplicationInfo tgri;
    local DeathMatchPlus deathMatchGameInfo;
    local Pawn p;
    local GameEventsPlayerInfo playerInfo;
    local GameEventsTeamInfo teamInfo;
    local TeamGamePlus teamGame;
    local class<GameEventsPublisherHelper> helper;
    local int i;

    helper = class'GameEventsPublisherHelper';
	arg = new class'GameEventArgs';
    arg.Name = CAPS(stateName);
    arg.InstigatorId = instigatorId;
    arg.IP = Level.GetAddressURL();
    arg.MaxPlayers = Level.Game.MaxPlayers;
    arg.Map = Left(string(Level), InStr(string(Level), ".")); // Level.GetMapName(Level.Game.Default.MapPrefix, "", 0);
    arg.GameType = class'GameEventsPublisherHelper'.static.GetItemName(string(Level.Game.Class));
    deathMatchGameInfo = DeathMatchPlus(Level.Game); // should be TeamGamePlus?
    arg.FragLimit = deathMatchGameInfo.FragLimit;
    arg.TimeLimit = deathMatchGameInfo.TimeLimit;
    arg.NumPlayers = deathMatchGameInfo.NumPlayers;
    arg.RemainingTime = deathMatchGameInfo.RemainingTime;
    tgri = TournamentGameReplicationInfo(Level.Game.GameReplicationInfo);
    arg.GoalTeamScore = tgri.GoalTeamScore;
    arg.GamePassword = Level.ConsoleCommand("get Engine.GameInfo GamePassword");
    arg.TimeSeconds = Level.TimeSeconds;
    arg.Pauser = Level.Pauser;
    arg.MatchStarted = Level.Game.GameReplicationInfo.RemainingMinute > 0;
    arg.MatchEnded = deathMatchGameInfo.bGameEnded;

    i = 0;
    foreach Level.AllActors(class'Pawn', p)
    {
        // Log("AllActors[Pawn]: "$p.PlayerReplicationInfo.PlayerName);
        playerInfo = new class'GameEventsPlayerInfo'();
        // Pawns with bIsPlayer include real spectators (bIsSpectator, Team 255). Players in
        // PlayerWaiting also have bIsSpectator set, but with bWaitingPlayer (see
        // TournamentGameReplicationInfo), so they must be kept.
        if (p.bIsPlayer && p.PlayerReplicationInfo != None
            && (!p.PlayerReplicationInfo.bIsSpectator || p.PlayerReplicationInfo.bWaitingPlayer))
        {
            playerInfo.Id = p.PlayerReplicationInfo.PlayerID;
            playerInfo.Index = i;
            playerInfo.Team = p.PlayerReplicationInfo.Team;
            playerInfo.Name = helper.static.Replace(p.PlayerReplicationInfo.PlayerName, " ", "\\t");
            playerInfo.Score = p.PlayerReplicationInfo.Score;
            playerInfo.DieCount = p.DieCount;
            playerInfo.KillCount = p.KillCount;
            playerInfo.Spree = p.Spree;
            if (PlayerPawn(p) != None) {
                playerInfo.Ready = PlayerPawn(p).bReadyToPlay;
                playerInfo.Password = PlayerPawn(p).Password;
            }
            arg.Players[i] = playerInfo;
            i++;
        }
    }
    // Players[] is indexed up to NumPlayers elsewhere; GameInfo.NumPlayers still counts
    // players who switched to spectating, so use the number actually listed.
    arg.NumPlayers = i;

    teamGame = TeamGamePlus(Level.Game);
    arg.MaxTeams = teamGame.MaxTeams;
    for (i = 0; i < arg.MaxTeams; i++) {
        teamInfo = new class'GameEventsTeamInfo'();
        teamInfo.Name = teamGame.Teams[i].TeamName;
        teamInfo.Score = teamGame.Teams[i].Score;
        teamInfo.Index = teamGame.Teams[i].TeamIndex;
        teamInfo.Size = teamGame.Teams[i].Size;
        arg.Teams[i] = teamInfo;
    }
    return arg;
}

function static PrintPlayers(GameEventArgs arg) {
    local GameEventsPlayerInfo p;
    local int i;

    for (i = 0; i < arg.NumPlayers; i++) // Bad way to figure out number of populated array size;
    {
        p = arg.GetPlayer(i);
        Log(i$"."@p.Name$": Ready:"$p.Ready$", Team:"$p.Team$", Password:"$p.Password);
    }
}

defaultproperties
{
      Name=""
      instigatorId=0
      CapturedFlagTeam=-1
      CaptureScorer=None
      IP=""
      GameType=""
      Map=""
      GamePassword=""
      TimeSeconds=0
      GoalTeamScore=0
      TimeLimit=0
      FragLimit=0
      MaxPlayers=0
      NumPlayers=0
      RemainingTime=0
      MaxTeams=0
      Pauser=""
      PugId=""
      MatchStarted=False
      MatchEnded=False
      Teams(0)=None
      Teams(1)=None
      Teams(2)=None
      Teams(3)=None
      Players(0)=None
      Players(1)=None
      Players(2)=None
      Players(3)=None
      Players(4)=None
      Players(5)=None
      Players(6)=None
      Players(7)=None
      Players(8)=None
      Players(9)=None
      Players(10)=None
      Players(11)=None
      Players(12)=None
      Players(13)=None
      Players(14)=None
      Players(15)=None
      Players(16)=None
      Players(17)=None
      Players(18)=None
      Players(19)=None
      Players(20)=None
      Players(21)=None
      Players(22)=None
      Players(23)=None
      Players(24)=None
      Players(25)=None
      Players(26)=None
      Players(27)=None
      Players(28)=None
      Players(29)=None
      Players(30)=None
      Players(31)=None
      Spectators(0)=None
      Spectators(1)=None
      Spectators(2)=None
      Spectators(3)=None
      Spectators(4)=None
      Spectators(5)=None
}

