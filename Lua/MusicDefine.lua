local MusicDefine = {}
MusicDefine.LogLevel = {
  Off = 0,
  Post = 1,
  Flow = 2,
  Verbose = 3
}
MusicDefine.DefaultLogLevel = MusicDefine.LogLevel.Flow
MusicDefine.Event = {
  AKE_Set_State_Process_Loading = 30016,
  AKE_Set_State_Process_Map = 30017,
  AKE_Set_State_Gameplay_Explore = 30013,
  AKE_Set_State_Gameplay_Combat = 30012,
  AKE_Set_State_Gameplay_Task = 30014,
  AKE_Set_State_Process_PlotA = 30183,
  AKE_Set_State_Process_Story = 30015,
  AKE_Set_State_Process_Cutscene = 30083,
  AKE_Set_State_Process_Select = 30065,
  AKE_Set_Func_Reset_Story_State = 120004,
  AKE_Set_State_BlackScreen_BEnter = 30438,
  AKE_Set_State_BlackScreen_BLeave = 30439,
  AKE_Set_State_SFXDialog_DEnter = 30614,
  AKE_Set_State_SFXDialog_DExit = 30615,
  AKE_Set_State_SFXUI_FullScreen = 30193,
  AKE_Set_State_SFXUI_ExitUI = 30194,
  AKE_Set_State_SFX_Normal = 30105,
  AKE_Stop_Sys_Login_Gen_Update_LP = 14207
}
local Event = MusicDefine.Event
MusicDefine.Layer = {Process = "Process", Gameplay = "Gameplay"}
local Layer = MusicDefine.Layer
MusicDefine.StateConfig = {
  Loading = {
    Layer = Layer.Process,
    Priority = 1001,
    Slots = {"State"},
    bKeepOnModuleSwitch = true
  },
  Freeze = {
    Layer = Layer.Process,
    Priority = 1000,
    Slots = {}
  },
  Scenario = {
    Layer = Layer.Process,
    Priority = 900,
    Slots = {"ResetStory", "State"}
  },
  UI = {
    Layer = Layer.Process,
    Priority = 800,
    Slots = {"State", "Detail"}
  },
  CreateRole = {
    Layer = Layer.Process,
    Priority = 700,
    Slots = {"State"}
  },
  CaseInspect = {
    Layer = Layer.Process,
    Priority = 600,
    Slots = {"State"},
    bReleaseOnNormalWorld = true
  },
  Map = {
    Layer = Layer.Process,
    Priority = 100,
    Slots = {"State"},
    bKeepOnModuleSwitch = true
  },
  Battle = {
    Layer = Layer.Gameplay,
    Priority = 300,
    Slots = {"State"},
    bReleaseOnNormalWorld = true
  },
  Task = {
    Layer = Layer.Gameplay,
    Priority = 200,
    Slots = {"State"},
    bReleaseOnWorldChange = true,
    PostLast = {
      [Event.AKE_Set_State_Gameplay_Task] = true
    }
  },
  Explore = {
    Layer = Layer.Gameplay,
    Priority = 100,
    Slots = {"State"},
    bKeepOnModuleSwitch = true
  }
}
MusicDefine.MapGameplay = {}
MusicDefine.WorldChangeAreaEvents = {
  [30302] = true
}
MusicDefine.bRepostMapOnNormalWorld = true
MusicDefine.Overlay = {
  BlackScreen = {
    Enter = Event.AKE_Set_State_BlackScreen_BEnter,
    Leave = Event.AKE_Set_State_BlackScreen_BLeave
  },
  FullScreenUI = {
    Enter = Event.AKE_Set_State_SFXUI_FullScreen,
    Leave = Event.AKE_Set_State_SFXUI_ExitUI
  },
  ScenarioSession = {
    Enter = Event.AKE_Set_State_SFXDialog_DEnter,
    Leave = Event.AKE_Set_State_SFXDialog_DExit
  }
}
MusicDefine.PreloadEvents = {
  Event.AKE_Set_State_Process_Loading,
  Event.AKE_Set_State_Process_Map,
  Event.AKE_Set_State_Gameplay_Explore,
  Event.AKE_Set_State_Gameplay_Combat,
  Event.AKE_Set_Func_Reset_Story_State,
  Event.AKE_Set_State_BlackScreen_BEnter,
  Event.AKE_Set_State_BlackScreen_BLeave,
  Event.AKE_Set_State_SFXDialog_DEnter,
  Event.AKE_Set_State_SFXDialog_DExit,
  Event.AKE_Set_State_SFXUI_FullScreen,
  Event.AKE_Set_State_SFXUI_ExitUI
}
return MusicDefine
