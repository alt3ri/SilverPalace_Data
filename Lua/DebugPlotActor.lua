local DebugPlotActor = {}
DebugPlotActor.IsInited = false

function DebugPlotActor:InitWidgetsData()
  local ModelName = "PlotActorSystem"
  local DT = {}
  local ComboboxData = {
    type = "combobox",
    elements = {},
    searchbox = true
  }
  local SpawnActorDT = {}
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if SPPlotActorManager then
    SpawnActorDT = SPPlotActorManager:UTF_GetAllPlotActorTypeID():ToTable()
    if next(SpawnActorDT) ~= nil then
    else
      return
    end
  end
  for index = 1, #SpawnActorDT do
    ComboboxData.elements[#ComboboxData.elements + 1] = SpawnActorDT[index]
  end
  local InputData = {
    type = "input",
    hinttext = "0 or 1",
    elements = {},
    value = "1"
  }
  local SpawnTable = {
    "PlotActorSystem",
    "\229\188\128\229\144\175\229\133\168\233\135\143LOG",
    self,
    self.ToggleDebug,
    {InputData}
  }
  local InputData = {
    type = "input",
    hinttext = "0 or 1",
    elements = {},
    value = "0"
  }
  local SpawnTable = {
    "PlotActorSystem",
    "CBT3\229\136\134\229\177\130Feature",
    self,
    self.SetCBT3LayeredFeature,
    {InputData}
  }
  local SpawnTable = {
    "PlotActorSystem",
    "\229\136\183\230\150\176Handle",
    self,
    self.RefreshHandle,
    {}
  }
  SpawnTable = {
    ModelName,
    "SpawnPlotActor",
    self,
    self.CallSpawnPlotActorAtLocation,
    {ComboboxData}
  }
  SpawnTable = {
    ModelName,
    "SpawnBindingActor",
    self,
    self.SpawnBindingActor,
    {ComboboxData}
  }
  local ComboboxData1 = {
    type = "combobox",
    elements = {},
    searchbox = true
  }
  local SpawnSceneNPCDT = {}
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if SPPlotActorManager then
    SpawnSceneNPCDT = SPPlotActorManager:UTF_GetAllSceneNPCTypeID():ToTable()
    if next(SpawnSceneNPCDT) ~= nil then
    else
      return
    end
  end
  for index = 1, #SpawnSceneNPCDT do
    ComboboxData1.elements[#ComboboxData1.elements + 1] = SpawnSceneNPCDT[index]
  end
  SpawnTable = {
    ModelName,
    "SpawnSceneNPC",
    self,
    self.CallSpawnSceneNPCAtLocation,
    {ComboboxData1}
  }
  self.Handles = {}
  local SceneNPCMatrixCountInputData = {
    type = "input",
    hinttext = "Count",
    elements = {},
    value = "16"
  }
  SpawnTable = {
    ModelName,
    "SpawnSceneNPC\230\150\185\233\152\181",
    self,
    self.CallSpawnSceneNPCMatrix,
    {SceneNPCMatrixCountInputData}
  }
  local DTBodyState = {}
  local DTHandle = _SP.LoadManager:SyncLoadAsset("/Game/LogicRes/DevelopGame/Plot/NameKeys/DT_SP_PlotActorBodyStateType.DT_SP_PlotActorBodyStateType", "GM")
  local LoadDT = _SP.LoadManager:GetLoadedAsset(DTHandle)
  local RowNames = UE.UDataTableFunctionLibrary.GetDataTableRowNames(LoadDT, nil):ToTable()
  for i = 1, #RowNames do
    local RowName = RowNames[i]
    local RowStruct = LoadDT.RowStruct()
    local Result = UE.UDataTableFunctionLibrary.GetDataTableRowFromName(LoadDT, RowName, RowStruct)
    if Result then
      local en = RowName
      local cn = RowStruct.DisplayName
      table.insert(DTBodyState, {en, cn})
    end
  end
  local DTBodyStateComboboxData = {
    type = "combobox",
    elements = {}
  }
  for index = 1, #DTBodyState do
    local info = DTBodyState[index]
    DTBodyStateComboboxData.elements[#DTBodyStateComboboxData.elements + 1] = string.format("%s|%s", info[1], info[2])
  end
  local DTBodyAction = {}
  local DTHandle = _SP.LoadManager:SyncLoadAsset("/Game/LogicRes/DevelopGame/Plot/NameKeys/DT_SP_PlotActorBodyActionType.DT_SP_PlotActorBodyActionType", "GM")
  local LoadDT = _SP.LoadManager:GetLoadedAsset(DTHandle)
  local RowNames = UE.UDataTableFunctionLibrary.GetDataTableRowNames(LoadDT, nil):ToTable()
  for i = 1, #RowNames do
    local RowName = RowNames[i]
    local RowStruct = LoadDT.RowStruct()
    local Result = UE.UDataTableFunctionLibrary.GetDataTableRowFromName(LoadDT, RowName, RowStruct)
    if Result then
      local en = RowName
      local cn = RowStruct.DisplayName
      table.insert(DTBodyAction, {en, cn})
    end
  end
  local DTBodyActionComboboxData = {
    type = "combobox",
    elements = {}
  }
  for index = 1, #DTBodyAction do
    local info = DTBodyAction[index]
    DTBodyActionComboboxData.elements[#DTBodyActionComboboxData.elements + 1] = string.format("%s|%s", info[1], info[2])
  end
  local DTAdditiveFacePoseCurve = {}
  local DTHandle = _SP.LoadManager:SyncLoadAsset("/Game/LogicRes/DevelopGame/Plot/NameKeys/DT_SP_PlotActorAdditiveFacePoseCurveType.DT_SP_PlotActorAdditiveFacePoseCurveType", "GM")
  local LoadDT = _SP.LoadManager:GetLoadedAsset(DTHandle)
  local RowNames = UE.UDataTableFunctionLibrary.GetDataTableRowNames(LoadDT, nil):ToTable()
  for i = 1, #RowNames do
    local RowName = RowNames[i]
    local RowStruct = LoadDT.RowStruct()
    local Result = UE.UDataTableFunctionLibrary.GetDataTableRowFromName(LoadDT, RowName, RowStruct)
    if Result then
      local en = RowName
      local cn = RowStruct.DisplayName
      table.insert(DTAdditiveFacePoseCurve, {en, cn})
    end
  end
  local DTAdditiveFacePoseCurveComboboxData = {
    type = "combobox",
    elements = {}
  }
  for index = 1, #DTAdditiveFacePoseCurve do
    local info = DTAdditiveFacePoseCurve[index]
    DTAdditiveFacePoseCurveComboboxData.elements[#DTAdditiveFacePoseCurveComboboxData.elements + 1] = string.format("%s|%s", info[1], info[2])
  end
  local DTEmotionState = {}
  local DTHandle = _SP.LoadManager:SyncLoadAsset("/Game/LogicRes/DevelopGame/Plot/NameKeys/DT_SP_PlotActorEmotionStateType.DT_SP_PlotActorEmotionStateType", "GM")
  local LoadDT = _SP.LoadManager:GetLoadedAsset(DTHandle)
  local RowNames = UE.UDataTableFunctionLibrary.GetDataTableRowNames(LoadDT, nil):ToTable()
  for i = 1, #RowNames do
    local RowName = RowNames[i]
    local RowStruct = LoadDT.RowStruct()
    local Result = UE.UDataTableFunctionLibrary.GetDataTableRowFromName(LoadDT, RowName, RowStruct)
    if Result then
      local en = RowName
      local cn = RowStruct.DisplayName
      table.insert(DTEmotionState, {en, cn})
    end
  end
  local DTEmotionStateComboboxData = {
    type = "combobox",
    elements = {}
  }
  for index = 1, #DTEmotionState do
    local info = DTEmotionState[index]
    DTEmotionStateComboboxData.elements[#DTEmotionStateComboboxData.elements + 1] = string.format("%s|%s", info[1], info[2])
  end
  local DTEmotionAction = {}
  local DTHandle = _SP.LoadManager:SyncLoadAsset("/Game/LogicRes/DevelopGame/Plot/NameKeys/DT_SP_PlotActorEmotionActionType.DT_SP_PlotActorEmotionActionType", "GM")
  local LoadDT = _SP.LoadManager:GetLoadedAsset(DTHandle)
  local RowNames = UE.UDataTableFunctionLibrary.GetDataTableRowNames(LoadDT, nil):ToTable()
  for i = 1, #RowNames do
    local RowName = RowNames[i]
    local RowStruct = LoadDT.RowStruct()
    local Result = UE.UDataTableFunctionLibrary.GetDataTableRowFromName(LoadDT, RowName, RowStruct)
    if Result then
      local en = RowName
      local cn = RowStruct.DisplayName
      table.insert(DTEmotionAction, {en, cn})
    end
  end
  local DTEmotionActionComboboxData = {
    type = "combobox",
    elements = {}
  }
  for index = 1, #DTEmotionAction do
    local info = DTEmotionAction[index]
    DTEmotionActionComboboxData.elements[#DTEmotionActionComboboxData.elements + 1] = string.format("%s|%s", info[1], info[2])
  end
  local DTPupilAction = {}
  local DTHandle = _SP.LoadManager:SyncLoadAsset("/Game/LogicRes/DevelopGame/Plot/NameKeys/DT_SP_PlotActorPupilActionType.DT_SP_PlotActorPupilActionType", "GM")
  local LoadDT = _SP.LoadManager:GetLoadedAsset(DTHandle)
  local RowNames = UE.UDataTableFunctionLibrary.GetDataTableRowNames(LoadDT, nil):ToTable()
  for i = 1, #RowNames do
    local RowName = RowNames[i]
    local RowStruct = LoadDT.RowStruct()
    local Result = UE.UDataTableFunctionLibrary.GetDataTableRowFromName(LoadDT, RowName, RowStruct)
    if Result then
      local en = RowName
      local cn = RowStruct.DisplayName
      table.insert(DTPupilAction, {en, cn})
    end
  end
  local DTPupilActionComboboxData = {
    type = "combobox",
    elements = {}
  }
  for index = 1, #DTPupilAction do
    local info = DTPupilAction[index]
    DTPupilActionComboboxData.elements[#DTPupilActionComboboxData.elements + 1] = string.format("%s|%s", info[1], info[2])
  end
  local HandlesComboboxData = {
    type = "combobox",
    elements = {}
  }
  for i = 0, #self.Handles do
    HandlesComboboxData.elements[#HandlesComboboxData.elements + 1] = self.Handles[i]
  end
  local ComboboxData = {
    type = "combobox",
    elements = {},
    searchbox = true
  }
  local SpawnItemDT = {}
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if SPPlotActorManager then
    SpawnItemDT = SPPlotActorManager:UTF_GetAllItemTypeID():ToTable()
    if next(SpawnItemDT) ~= nil then
    else
      return
    end
  end
  for index = 1, #SpawnItemDT do
    ComboboxData.elements[#ComboboxData.elements + 1] = SpawnItemDT[index]
  end
  SpawnTable = {
    ModelName,
    "\230\140\130\230\142\165\233\129\147\229\133\183",
    self,
    self.UTF_SpawnItem,
    {HandlesComboboxData, ComboboxData}
  }
  SpawnTable = {
    ModelName,
    "\229\188\128\229\167\139\231\187\145\229\174\154",
    self,
    self.RequestBinding,
    {HandlesComboboxData}
  }
  SpawnTable = {
    ModelName,
    "\231\187\147\230\157\159\231\187\145\229\174\154",
    self,
    self.ExitBinding,
    {HandlesComboboxData}
  }
  local InputBlendIn = {
    type = "input",
    hinttext = "in",
    elements = {},
    value = "0.1"
  }
  local InputBlendOut = {
    type = "input",
    hinttext = "out",
    elements = {},
    value = "0.1"
  }
  local InputPlayRate = {
    type = "input",
    hinttext = "pr",
    elements = {},
    value = "1.0"
  }
  local InputClampX = {
    type = "input",
    hinttext = "X",
    elements = {},
    value = "0"
  }
  local InputClampY = {
    type = "input",
    hinttext = "Y",
    elements = {},
    value = "0"
  }
  self.EPlotActorAnimState = {
    None = UE.EPlotActorAnimState.None,
    Stand_IdleLoop = UE.EPlotActorAnimState.Stand_IdleLoop,
    Sit_IdleLoop = UE.EPlotActorAnimState.Sit_IdleLoop,
    Stand_MoveLoop = UE.EPlotActorAnimState.Stand_MoveLoop
  }
  SpawnTable = {
    "PlotActorSystem",
    "\232\186\171\228\189\147State",
    self,
    self.CBT2PLOT_BodyState,
    {
      HandlesComboboxData,
      DTBodyStateComboboxData,
      InputBlendIn,
      InputBlendOut,
      InputPlayRate
    }
  }
  SpawnTable = {
    "PlotActorSystem",
    "\232\186\171\228\189\147Action",
    self,
    self.CBT2PLOT_BodyAction,
    {
      HandlesComboboxData,
      DTBodyStateComboboxData,
      DTBodyActionComboboxData,
      InputBlendIn,
      InputBlendOut,
      InputPlayRate
    }
  }
  SpawnTable = {
    "PlotActorSystem",
    "\232\186\171\228\189\147Trans",
    self,
    self.CBT2PLOT_BodyTrans,
    {
      HandlesComboboxData,
      DTBodyStateComboboxData,
      DTBodyStateComboboxData,
      InputBlendIn,
      InputBlendOut,
      InputPlayRate
    }
  }
  local InputAnimPath = {type = "input", hinttext = "path"}
  SpawnTable = {
    "PlotActorSystem",
    "\232\186\171\228\189\147\231\178\190\228\191\174Once",
    self,
    self.CBT2PLOT_BodySpecialOnce,
    {
      HandlesComboboxData,
      InputAnimPath,
      InputBlendIn,
      InputBlendOut,
      InputPlayRate,
      InputClampX,
      InputClampY
    }
  }
  SpawnTable = {
    "PlotActorSystem",
    "\232\186\171\228\189\147\231\178\190\228\191\174Loop",
    self,
    self.CBT2PLOT_BodySpecialLoop,
    {
      HandlesComboboxData,
      InputAnimPath,
      InputBlendIn,
      InputBlendOut,
      InputPlayRate,
      InputClampX,
      InputClampY
    }
  }
  local InputData = {
    type = "input",
    hinttext = "MouthWeight",
    elements = {},
    value = "1"
  }
  SpawnTable = {
    "PlotActorSystem",
    "\232\161\168\230\131\133State",
    self,
    self.CBT2PLOT_EmotionState,
    {
      HandlesComboboxData,
      DTEmotionStateComboboxData,
      InputBlendIn,
      InputBlendOut,
      InputPlayRate,
      InputData
    }
  }
  SpawnTable = {
    "PlotActorSystem",
    "\232\161\168\230\131\133Action",
    self,
    self.CBT2PLOT_EmotionAction,
    {
      HandlesComboboxData,
      DTEmotionStateComboboxData,
      DTEmotionActionComboboxData,
      InputBlendIn,
      InputBlendOut,
      InputPlayRate
    }
  }
  SpawnTable = {
    "PlotActorSystem",
    "\232\161\168\230\131\133Trans",
    self,
    self.CBT2PLOT_EmotionTrans,
    {
      HandlesComboboxData,
      DTEmotionStateComboboxData,
      DTEmotionStateComboboxData,
      InputBlendIn,
      InputBlendOut,
      InputPlayRate
    }
  }
  local InputLoop = {
    type = "input",
    hinttext = "loop",
    elements = {},
    value = "false"
  }
  local InputScale = {
    type = "input",
    hinttext = "scale",
    elements = {},
    value = "1"
  }
  SpawnTable = {
    "PlotActorSystem",
    "\231\158\179\229\173\148\229\138\168\228\189\156",
    self,
    self.CBT3PLOT_PupilAction,
    {
      HandlesComboboxData,
      DTPupilActionComboboxData,
      InputLoop,
      InputBlendIn,
      InputScale
    }
  }
  SpawnTable = {
    "PlotActorSystem",
    "\232\161\168\230\131\133\231\178\190\228\191\174Once",
    self,
    self.CBT2PLOT_EmotionSpecialOnce,
    {
      HandlesComboboxData,
      InputAnimPath,
      InputBlendIn,
      InputBlendOut,
      InputScale,
      InputLoop
    }
  }
  SpawnTable = {
    "PlotActorSystem",
    "\229\138\160\232\189\189\229\143\163\229\158\139\229\138\168\231\148\187",
    self,
    self.LoadFacialAnim,
    {HandlesComboboxData, InputAnimPath}
  }
  SpawnTable = {
    "PlotActorSystem",
    "\229\129\156\230\173\162\229\143\163\229\158\139\229\138\168\231\148\187",
    self,
    self.StopFacialAnim,
    {HandlesComboboxData}
  }
  SpawnTable = {
    "PlotActorSystem",
    "\229\188\128\229\167\139\231\168\139\229\186\143\229\140\150\229\143\163\229\158\139",
    self,
    self.StartProceduralLip,
    {HandlesComboboxData, InputBlendIn}
  }
  SpawnTable = {
    "PlotActorSystem",
    "\231\187\147\230\157\159\231\168\139\229\186\143\229\140\150\229\143\163\229\158\139",
    self,
    self.StopProceduralLip,
    {HandlesComboboxData, InputBlendOut}
  }
  SpawnTable = {
    "PlotActorSystem",
    "\229\188\128\229\167\139\231\168\139\229\186\143\229\140\150\229\143\163\229\158\139TypeD",
    self,
    self.StartProceduralLipTypeD,
    {HandlesComboboxData, InputBlendIn}
  }
  SpawnTable = {
    "PlotActorSystem",
    "\231\187\147\230\157\159\231\168\139\229\186\143\229\140\150\229\143\163\229\158\139TypeD",
    self,
    self.StopProceduralLipTypeD,
    {HandlesComboboxData, InputBlendOut}
  }
  local InputAdditiveFacePoseWeight = {
    type = "input",
    hinttext = "Weight",
    elements = {},
    value = "1.0"
  }
  SpawnTable = {
    "PlotActorSystem",
    "\233\162\132\232\167\136\229\143\160\229\138\160\232\161\168\230\131\133Pose",
    self,
    self.SetAdditiveFacePoseCurve,
    {
      HandlesComboboxData,
      DTAdditiveFacePoseCurveComboboxData,
      InputAdditiveFacePoseWeight
    }
  }
  SpawnTable = {
    "PlotActorSystem",
    "\233\135\141\231\189\174\229\143\160\229\138\160\232\161\168\230\131\133Pose",
    self,
    self.ResetAdditiveFacePoseCurves,
    {HandlesComboboxData}
  }
  local InputGlobalPlayRate = {
    type = "input",
    hinttext = "PlayRate",
    elements = {},
    value = "1.0"
  }
  SpawnTable = {
    "PlotActorSystem",
    "SetPlayRate",
    self,
    self.SetGlobalPlayRate,
    {HandlesComboboxData, InputGlobalPlayRate}
  }
  SpawnTable = {
    "PlotActorSystem",
    "PausePlot",
    self,
    self.PausePlotActor,
    {HandlesComboboxData}
  }
  SpawnTable = {
    "PlotActorSystem",
    "ResumePlot",
    self,
    self.ResumePlotActor,
    {HandlesComboboxData}
  }
  local InputData = {
    type = "input",
    hinttext = "Curve",
    elements = {}
  }
  SpawnTable = {
    "PlotActorSystem",
    "\228\189\141\231\167\187\230\155\178\231\186\191\231\167\187\229\138\168",
    self,
    self.MoveToPlayerWithCurve,
    {HandlesComboboxData, InputData}
  }
  local InputData = {
    type = "input",
    hinttext = "Speed",
    elements = {},
    value = 300
  }
  SpawnTable = {
    "PlotActorSystem",
    "\233\128\159\229\186\166\229\143\130\230\149\176\231\167\187\229\138\168",
    self,
    self.MoveToPlayerWithSpeed,
    {HandlesComboboxData, InputData}
  }
  SpawnTable = {
    "PlotActorSystem",
    "\233\128\131\232\183\145",
    self,
    self.MoveAwayFromPlayer,
    {HandlesComboboxData}
  }
  local InputData = {
    type = "input",
    elements = {},
    value = 1
  }
  SpawnTable = {
    "PlotActorSystem",
    "\232\183\159\233\154\143\231\167\187\229\138\168",
    self,
    self.FollowHostPlayer,
    {HandlesComboboxData, InputData}
  }
  SpawnTable = {
    "PlotActorSystem",
    "\231\137\181\230\137\139\232\183\159\233\154\143",
    self,
    self.FollowHostPlayerHandHold,
    {HandlesComboboxData, InputData}
  }
  SpawnTable = {
    "PlotActorSystem",
    "\231\137\181\230\137\139\229\184\166\232\191\155\229\133\165\229\138\168\231\148\187",
    self,
    self.StartHandHoldWithEnterAnim,
    {HandlesComboboxData, InputData}
  }
  local InputData = {
    type = "input",
    hinttext = "Instant",
    elements = {},
    value = "0"
  }
  SpawnTable = {
    "PlotActorSystem",
    "LookAtPlayerOnce",
    self,
    self.LookAtPlayerOnce,
    {HandlesComboboxData, InputData}
  }
  SpawnTable = {
    "PlotActorSystem",
    "LookAtPlayer",
    self,
    self.LookAtPlayer,
    {HandlesComboboxData}
  }
  local InputData = {
    type = "input",
    hinttext = "instant",
    elements = {},
    value = "0"
  }
  SpawnTable = {
    "PlotActorSystem",
    "StopLookAt",
    self,
    self.StopLookAt,
    {HandlesComboboxData, InputData}
  }
  DT = {
    {"Normal", "\230\173\163\229\184\184"},
    {"EyeOnly", "\231\156\188\231\157\155"}
  }
  ComboboxData = {
    type = "combobox",
    elements = {}
  }
  for index = 1, #DT do
    local info = DT[index]
    ComboboxData.elements[#ComboboxData.elements + 1] = info[1] .. "|" .. info[2]
  end
  SpawnTable = {
    "PlotActorSystem",
    "ChangeLookAtMode",
    self,
    self.ChangeLookAtMode,
    {HandlesComboboxData, ComboboxData}
  }
  local MultiTargetEnableInput = {
    type = "input",
    hinttext = "0 or 1",
    elements = {},
    value = "1"
  }
  SpawnTable = {
    ModelName,
    "MultiTargetLookAt Enable",
    self,
    self.SetMultiTargetLookAtEnabled,
    {HandlesComboboxData, MultiTargetEnableInput}
  }
  SpawnTable = {
    ModelName,
    "MultiTargetLookAt Reset",
    self,
    self.ResetMultiTargetLookAt,
    {HandlesComboboxData}
  }
  SpawnTable = {
    ModelName,
    "MultiTargetLookAt Test",
    self,
    self.TestMultiTargetLookAt,
    {HandlesComboboxData}
  }
  local HeadTiltInput = {
    type = "input",
    hinttext = "HeadTilt \229\186\166",
    elements = {},
    value = "0"
  }
  SpawnTable = {
    ModelName,
    "Layered LookAtPlayer (HeadTilt)",
    self,
    self.LayeredLookAtPlayerWithHeadTilt,
    {HandlesComboboxData, HeadTiltInput}
  }
  local UseModifyBoneInput = {
    type = "input",
    hinttext = "Use ModifyBone 0 or 1",
    elements = {},
    value = "1"
  }
  local EyeResYawInput = {
    type = "input",
    hinttext = "EyeRes Yaw \229\186\166\239\188\136\231\169\186=\231\142\169\229\174\182\228\189\141\231\189\174\239\188\137",
    elements = {},
    value = ""
  }
  local EyeResPitchInput = {
    type = "input",
    hinttext = "EyeRes Pitch \229\186\166\239\188\136\231\169\186=\231\142\169\229\174\182\228\189\141\231\189\174\239\188\137",
    elements = {},
    value = ""
  }
  SpawnTable = {
    ModelName,
    "MultiTarget LookAtPlayer (HeadTilt)",
    self,
    self.MultiTargetLookAtPlayerWithHeadTilt,
    {
      HandlesComboboxData,
      HeadTiltInput,
      UseModifyBoneInput,
      EyeResYawInput,
      EyeResPitchInput
    }
  }
  local InputData1 = {
    type = "input",
    hinttext = "X",
    elements = {}
  }
  local InputData2 = {
    type = "input",
    hinttext = "Y",
    elements = {}
  }
  local InputData3 = {
    type = "input",
    hinttext = "Z",
    elements = {}
  }
  local InputData4 = {
    type = "input",
    hinttext = "size",
    elements = {},
    value = "1"
  }
  SpawnTable = {
    "PlotActorSystem",
    "EnableWind",
    self,
    self.EnableWind,
    {
      HandlesComboboxData,
      InputData1,
      InputData2,
      InputData3,
      InputData4
    }
  }
  SpawnTable = {
    "PlotActorSystem",
    "DisableWind",
    self,
    self.DisableWind,
    {HandlesComboboxData}
  }
  local InputRainyWet = {
    type = "input",
    hinttext = "0 or 1",
    elements = {},
    value = "0"
  }
  SpawnTable = {
    "PlotActorSystem",
    "SetRainyWetness",
    self,
    self.SetRainyWetness,
    {HandlesComboboxData, InputRainyWet}
  }
  local InputColorCardID = {
    type = "input",
    hinttext = "ColorID(-1=\232\191\152\229\142\159)",
    elements = {},
    value = "-1"
  }
  SpawnTable = {
    "PlotActorSystem",
    "\232\174\190\231\189\174\230\141\162\232\137\178\229\141\161",
    self,
    self.SetPlotColorCardID,
    {HandlesComboboxData, InputColorCardID}
  }
  local InputFadeInstant = {
    type = "input",
    hinttext = "0 or 1",
    elements = {},
    value = "0"
  }
  SpawnTable = {
    "PlotActorSystem",
    "FadeIn",
    self,
    self.FadeIn,
    {HandlesComboboxData, InputFadeInstant}
  }
  SpawnTable = {
    "PlotActorSystem",
    "FadeOut",
    self,
    self.FadeOut,
    {HandlesComboboxData, InputFadeInstant}
  }
  SpawnTable = {
    "PlotActorSystem",
    "ShowLOD",
    self,
    self.UTF_ShowLOD,
    {InputData, InputData}
  }
  SpawnTable = {
    "PlotActorSystem",
    "TestHit",
    self,
    self.UTF_TestHit,
    {HandlesComboboxData}
  }
  local InputDistance = {
    type = "input",
    hinttext = "\232\183\157\231\166\187(cm)",
    elements = {},
    value = "300"
  }
  local InputZOffset = {
    type = "input",
    hinttext = "Z\229\129\143\231\167\187(cm)",
    elements = {},
    value = "0"
  }
  local PreviewTypeIDComboboxData = {
    type = "combobox",
    elements = {},
    searchbox = true
  }
  for index = 1, #SpawnActorDT do
    PreviewTypeIDComboboxData.elements[#PreviewTypeIDComboboxData.elements + 1] = SpawnActorDT[index]
  end
  local FilterStateComboboxData = {
    type = "combobox",
    elements = {}
  }
  for index = 1, #DTBodyStateComboboxData.elements do
    FilterStateComboboxData.elements[#FilterStateComboboxData.elements + 1] = DTBodyStateComboboxData.elements[index]
  end
  SpawnTable = {
    "PlotActorSystem",
    "\231\148\159\230\136\144\232\186\171\228\189\147\229\138\168\231\148\187\231\159\169\233\152\181",
    self,
    self.GenerateBodyAnimMatrix,
    {
      PreviewTypeIDComboboxData,
      FilterStateComboboxData,
      InputDistance,
      InputZOffset
    }
  }
  SpawnTable = {
    "PlotActorSystem",
    "\233\148\128\230\175\129\231\159\169\233\152\181",
    self,
    self.DestroyAnimMatrix,
    {PreviewTypeIDComboboxData}
  }
  SpawnTable = {
    "PlotActorSystem",
    "\233\148\128\230\175\129\229\133\168\233\131\168\231\159\169\233\152\181",
    self,
    self.DestroyAllAnimMatrix,
    {}
  }
  if _SP.IsEditor then
    self.PartConfigPathByName = {}
    local PartConfigElements = {}
    local PartConfigList = SPPlotActorManager:UTF_GetAvatarPartConfigAssetList():ToTable()
    for index = 1, #PartConfigList do
      local path = PartConfigList[index]
      local name = path:match("([^/%.]+)%.[^%.]+$")
      if name then
        self.PartConfigPathByName[name] = path
        PartConfigElements[#PartConfigElements + 1] = name
      end
    end
    local PartConfigComboboxData = {
      type = "combobox",
      elements = PartConfigElements,
      searchbox = true
    }
    SpawnTable = {
      ModelName,
      "\230\144\156\231\180\162\229\188\149\231\148\168ID",
      self,
      self.SearchPlotIDsByPartConfig,
      {PartConfigComboboxData}
    }
    local PlotIDComboboxData = {
      type = "combobox",
      elements = {},
      searchbox = true
    }
    SpawnTable = {
      ModelName,
      "Spawn\229\188\149\231\148\168\230\188\148\229\145\152",
      self,
      self.SpawnPlotByRefID,
      {PlotIDComboboxData}
    }
    local PartNameComboboxData = {
      type = "combobox",
      elements = {},
      searchbox = true
    }
    SpawnTable = {
      ModelName,
      "\229\161\171\229\133\133State",
      self,
      self.FillGroupNamesByPart,
      {PartNameComboboxData}
    }
    local GroupNameComboboxData = {
      type = "combobox",
      elements = {},
      searchbox = true
    }
    SpawnTable = {
      ModelName,
      "ApplyPartVisibility",
      self,
      self.ApplyPartGroupVisibility,
      {HandlesComboboxData, GroupNameComboboxData}
    }
  end
end

function DebugPlotActor:RefreshHandle(DeltaTime)
  local Handles = {}
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if SPPlotActorManager then
    Handles = SPPlotActorManager:UTF_GetAllPlotHandle():ToTable()
    if next(Handles) ~= nil then
    else
      return
    end
  end
  self.Handles = {}
  for index = 1, #Handles do
    self.Handles[#self.Handles + 1] = Handles[index]
  end
  local Titles = {
    "\232\186\171\228\189\147State",
    "\232\186\171\228\189\147Action",
    "\232\186\171\228\189\147Trans",
    "\232\186\171\228\189\147\231\178\190\228\191\174Once",
    "\232\186\171\228\189\147\231\178\190\228\191\174Loop",
    "\232\161\168\230\131\133State",
    "\232\161\168\230\131\133Action",
    "\232\161\168\230\131\133Trans",
    "\231\158\179\229\173\148\229\138\168\228\189\156",
    "\232\161\168\230\131\133\231\178\190\228\191\174Once",
    "\228\189\141\231\167\187\230\155\178\231\186\191\231\167\187\229\138\168",
    "\233\128\159\229\186\166\229\143\130\230\149\176\231\167\187\229\138\168",
    "\233\128\131\232\183\145",
    "\232\183\159\233\154\143\231\167\187\229\138\168",
    "\231\137\181\230\137\139\232\183\159\233\154\143",
    "\231\137\181\230\137\139\229\184\166\232\191\155\229\133\165\229\138\168\231\148\187",
    "LookAtPlayer",
    "LookAtPlayerOnce",
    "StopLookAt",
    "ChangeLookAtMode",
    "MultiTargetLookAt Enable",
    "MultiTargetLookAt Reset",
    "MultiTargetLookAt Test",
    "Layered LookAtPlayer (HeadTilt)",
    "MultiTarget LookAtPlayer (HeadTilt)",
    "\229\129\156\230\173\162\229\143\163\229\158\139\229\138\168\231\148\187",
    "\229\138\160\232\189\189\229\143\163\229\158\139\229\138\168\231\148\187",
    "\229\188\128\229\167\139\231\168\139\229\186\143\229\140\150\229\143\163\229\158\139",
    "\231\187\147\230\157\159\231\168\139\229\186\143\229\140\150\229\143\163\229\158\139",
    "\229\188\128\229\167\139\231\168\139\229\186\143\229\140\150\229\143\163\229\158\139TypeD",
    "\231\187\147\230\157\159\231\168\139\229\186\143\229\140\150\229\143\163\229\158\139TypeD",
    "\233\162\132\232\167\136\229\143\160\229\138\160\232\161\168\230\131\133Pose",
    "\233\135\141\231\189\174\229\143\160\229\138\160\232\161\168\230\131\133Pose",
    "SetPlayRate",
    "PausePlot",
    "ResumePlot",
    "EnableWind",
    "DisableWind",
    "TestHit",
    "\230\140\130\230\142\165\233\129\147\229\133\183",
    "\229\188\128\229\167\139\231\187\145\229\174\154",
    "\231\187\147\230\157\159\231\187\145\229\174\154",
    "SetRainyWetness",
    "\232\174\190\231\189\174\230\141\162\232\137\178\229\141\161",
    "FadeIn",
    "FadeOut",
    "ApplyPartVisibility"
  }
  for i = 1, #Titles do
    local SpawnTable = {
      "PlotActorSystem",
      Titles[i],
      {
        {
          index = 1,
          elements = self.Handles
        }
      }
    }
  end
end

function DebugPlotActor:CallSpawnPlotActorAtLocation(element)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  SPPlotActorManager:UTF_SpawnPlot(tonumber(element), false)
end

function DebugPlotActor:CallSpawnSceneNPCAtLocation(element)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  SPPlotActorManager:UTF_SpawnPlot(tonumber(element), true)
end

function DebugPlotActor:CallSpawnSceneNPCMatrix(count)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  SPPlotActorManager:UTF_SpawnSceneNPCMatrix(tonumber(count))
end

function DebugPlotActor:CBT2PLOT_BodyState(handle, state, blendin, blendout, pr)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  local param = UE.FPlotAnimPlayBasicParam()
  param.BlendIn.BlendTime = tonumber(blendin)
  param.BlendOut.BlendTime = tonumber(blendout)
  param.PlayRate = tonumber(pr)
  local stateName = UE.FPlotActorBodyStateType()
  stateName.ID = state
  SPPlotActorManager:PlotAnim_BodyState(tonumber(handle), stateName, param)
end

function DebugPlotActor:CBT2PLOT_BodyAction(handle, state, action, blendin, blendout, pr)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  local param = UE.FPlotAnimPlayBasicParam()
  param.BlendIn.BlendTime = tonumber(blendin)
  param.BlendOut.BlendTime = tonumber(blendout)
  param.PlayRate = tonumber(pr)
  local stateName = UE.FPlotActorBodyStateType()
  stateName.ID = state
  local actionName = UE.FPlotActorBodyActionType()
  actionName.ID = action
  SPPlotActorManager:PlotAnim_BodyAction(tonumber(handle), stateName, actionName, param)
end

function DebugPlotActor:CBT2PLOT_BodyTrans(handle, state, to, blendin, blendout, pr)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  local param = UE.FPlotAnimPlayBasicParam()
  param.BlendIn.BlendTime = tonumber(blendin)
  param.BlendOut.BlendTime = tonumber(blendout)
  param.PlayRate = tonumber(pr)
  local stateName = UE.FPlotActorBodyStateType()
  stateName.ID = state
  local toName = UE.FPlotActorBodyStateType()
  toName.ID = to
  SPPlotActorManager:PlotAnim_BodyTrans(tonumber(handle), stateName, toName, param)
  SPPlotActorManager:PlotAnim_BodyState(tonumber(handle), toName, param)
end

function DebugPlotActor:CBT2PLOT_EmotionState(handle, state, blendin, blendout, pr, mouthWeight)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  local param = UE.FPlotAnimPlayBasicParam()
  param.BlendIn.BlendTime = tonumber(blendin)
  param.BlendOut.BlendTime = tonumber(blendout)
  param.PlayRate = tonumber(pr)
  param.PlayWeightScale = tonumber(mouthWeight)
  local stateName = UE.FPlotActorEmotionStateType()
  stateName.ID = state
  SPPlotActorManager:PlotAnim_EmotionState(tonumber(handle), stateName, param)
end

function DebugPlotActor:CBT2PLOT_EmotionAction(handle, state, action, blendin, blendout, pr)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  local param = UE.FPlotAnimPlayBasicParam()
  param.BlendIn.BlendTime = tonumber(blendin)
  param.BlendOut.BlendTime = tonumber(blendout)
  param.PlayRate = tonumber(pr)
  local stateName = UE.FPlotActorEmotionStateType()
  stateName.ID = state
  local actionName = UE.FPlotActorEmotionActionType()
  actionName.ID = action
  SPPlotActorManager:PlotAnim_EmotionAction(tonumber(handle), stateName, actionName, param)
end

function DebugPlotActor:CBT2PLOT_EmotionTrans(handle, state, to, blendin, blendout, pr)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  local param = UE.FPlotAnimPlayBasicParam()
  param.BlendIn.BlendTime = tonumber(blendin)
  param.BlendOut.BlendTime = tonumber(blendout)
  param.PlayRate = tonumber(pr)
  local stateName = UE.FPlotActorEmotionStateType()
  stateName.ID = state
  local toName = UE.FPlotActorEmotionStateType()
  toName.ID = to
  SPPlotActorManager:PlotAnim_EmotionTrans(tonumber(handle), stateName, toName, param)
  SPPlotActorManager:PlotAnim_EmotionState(tonumber(handle), toName, true, param)
end

function DebugPlotActor:CBT2PLOT_BodySpecialLoop(handle, path, blendin, blendout, pr, _start, _end)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  SPPlotActorManager:UTF_LoadAndPlaySpecial(tonumber(handle), path, true, tonumber(pr), tonumber(blendin), tonumber(blendout), tonumber(_start), tonumber(_end))
end

function DebugPlotActor:CBT2PLOT_BodySpecialOnce(handle, path, blendin, blendout, pr, _start, _end)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  SPPlotActorManager:UTF_LoadAndPlaySpecial(tonumber(handle), path, false, tonumber(pr), tonumber(blendin), tonumber(blendout), tonumber(_start), tonumber(_end))
end

function DebugPlotActor:CBT2PLOT_EmotionSpecialOnce(handle, path, blendin, blendout, scale, loop)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  SPPlotActorManager:UTF_LoadAndPlaySpecialEmotion(tonumber(handle), path, tonumber(blendin), tonumber(blendout), tonumber(scale), "true" == loop)
end

function DebugPlotActor:ChangeLookAtMode(handle, element)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  local x = UE.FSPPlotActorLookAtWeightMode(element)
  x.ID = element
  SPPlotActorManager:SetLookAtBodyPartMode(tonumber(handle), x)
end

function DebugPlotActor:SetLookAtTargetPlotActor(handle1, handle2)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  SPPlotActorManager:SetLookAtTargetPlotActor(tonumber(handle1), tonumber(handle2))
end

function DebugPlotActor:MoveToPlayer(handle, path)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  SPPlotActorManager:UTF_LoadCurveAndMoveToPlayer(tonumber(handle), path)
end

function DebugPlotActor:MoveToPlayerWithSpeed(handle, speed)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  local playerTransform = SPPlotActorManager:UTF_GetHostPlayerFootTransform()
  SPPlotActorManager:MoveToLocationWithSpeed(tonumber(handle), playerTransform.Translation, tonumber(speed))
end

function DebugPlotActor:MoveAwayFromPlayer(handle)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  local playerTransform = SPPlotActorManager:UTF_GetHostPlayerFootTransform()
  SPPlotActorManager:RunAway(tonumber(handle), playerTransform.Translation, 10)
end

function DebugPlotActor:FollowHostPlayer(handle, b)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn(string.format("DebugPlotActor:LookAtPlayer SPPlotActorManager is nil"))
    return
  end
  local P = SPPlotActorManager:UTF_GetHostPlayer()
  if "1" == b then
    SPPlotActorManager:StartFollowMove(tonumber(handle), P, 0)
    return
  end
  SPPlotActorManager:EndFollowMove(tonumber(handle))
end

function DebugPlotActor:FollowHostPlayerHandHold(handle, b)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn(string.format("DebugPlotActor:FollowHostPlayerHandHold SPPlotActorManager is nil"))
    return
  end
  local P = SPPlotActorManager:UTF_GetHostPlayer()
  if "1" == b then
    SPPlotActorManager:StartFollowMove(tonumber(handle), P, 1)
    return
  end
  SPPlotActorManager:EndFollowMove(tonumber(handle))
end

function DebugPlotActor:StartHandHoldWithEnterAnim(handle, b)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn(string.format("DebugPlotActor:StartHandHoldWithEnterAnim SPPlotActorManager is nil"))
    return
  end
  local P = SPPlotActorManager:UTF_GetHostPlayer()
  if "1" == b then
    SPPlotActorManager:StartHandHold(tonumber(handle), P, true)
    return
  end
  SPPlotActorManager:StartHandHold(tonumber(handle), P, false)
end

function DebugPlotActor:LookAtPlayerOnce(handle, bInstant)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn(string.format("DebugPlotActor:LookAtPlayerOnce SPPlotActorManager is nil"))
    return
  end
  local playerTransform = SPPlotActorManager:UTF_GetHostPlayerFootTransform()
  local Target = UE.FVector(playerTransform.Translation.X, playerTransform.Translation.Y, playerTransform.Translation.Z + 150)
  SPPlotActorManager:SetLookAtTargetPoint(tonumber(handle), Target, 1, "1" == bInstant)
end

function DebugPlotActor:LookAtPlayer(handle)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn(string.format("DebugPlotActor:LookAtPlayer SPPlotActorManager is nil"))
    return
  end
  local P = SPPlotActorManager:UTF_GetHostPlayer()
  SPPlotActorManager:SetLookAtTargetActor(tonumber(handle), P, true, "head")
end

function DebugPlotActor:StopLookAt(handle, bInstant)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  SPPlotActorManager:ResetLookAt(tonumber(handle), "1" == bInstant)
end

function DebugPlotActor:SetMultiTargetLookAtEnabled(handle, enabled)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    return
  end
  local PlotHandle = tonumber(handle)
  local bEnable = "1" == enabled
  if not bEnable then
    SPPlotActorManager:UTF_SetRandomMultiTargetLookAtTest(PlotHandle, false)
  end
  SPPlotActorManager:SetUseMultiTargetLookAt(PlotHandle, bEnable)
end

function DebugPlotActor:ResetMultiTargetLookAt(handle)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    return
  end
  local PlotHandle = tonumber(handle)
  SPPlotActorManager:UTF_SetRandomMultiTargetLookAtTest(PlotHandle, false)
  SPPlotActorManager:ResetMultiTargetLookAt(PlotHandle)
end

function DebugPlotActor:TestMultiTargetLookAt(handle)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    return
  end
  local PlotHandle = tonumber(handle)
  if SPPlotActorManager:SetUseMultiTargetLookAt(PlotHandle, true) then
    SPPlotActorManager:UTF_SetRandomMultiTargetLookAtTest(PlotHandle, true)
  end
end

local PlayerLookAtHeights = {
  Body = 100,
  Head = 150,
  Eye = 165
}

local function GetPlayerLookAtPoint(footTransform, height)
  return UE.FVector(footTransform.Translation.X, footTransform.Translation.Y, footTransform.Translation.Z + height)
end

function DebugPlotActor:LayeredLookAtPlayerWithHeadTilt(handle, headTilt)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn(string.format("DebugPlotActor:LayeredLookAtPlayerWithHeadTilt SPPlotActorManager is nil"))
    return
  end
  SPPlotActorManager:SetUseMultiTargetLookAt(tonumber(handle), false)
  local playerTransform = SPPlotActorManager:UTF_GetHostPlayerFootTransform()
  local Target = GetPlayerLookAtPoint(playerTransform, PlayerLookAtHeights.Head)
  SPPlotActorManager:SetLookAtTargetPoint(tonumber(handle), Target, 1, true, tonumber(headTilt) or 0)
end

function DebugPlotActor:MultiTargetLookAtPlayerWithHeadTilt(handle, headTilt, bUseModifyBone, eyeResYaw, eyeResPitch)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn(string.format("DebugPlotActor:MultiTargetLookAtPlayerWithHeadTilt SPPlotActorManager is nil"))
    return
  end
  local PlotHandle = tonumber(handle)
  if not SPPlotActorManager:SetUseMultiTargetLookAt(PlotHandle, true) then
    _SP.Logger.LogWarn(string.format("DebugPlotActor:MultiTargetLookAtPlayerWithHeadTilt MultiTarget unavailable, handle=%s", tostring(handle)))
    return
  end
  SPPlotActorManager:UTF_SetRandomMultiTargetLookAtTest(PlotHandle, false)
  local playerTransform = SPPlotActorManager:UTF_GetHostPlayerFootTransform()
  local Input = UE.FPlotLookAtMultiInput()
  Input.BodyTargetWorldLocation = GetPlayerLookAtPoint(playerTransform, PlayerLookAtHeights.Body)
  Input.HeadTargetWorldLocation = GetPlayerLookAtPoint(playerTransform, PlayerLookAtHeights.Head)
  Input.HeadTiltBlendInput = tonumber(headTilt) or 0
  Input.bApplyHeadTiltInAnimNode = "1" ~= bUseModifyBone
  if nil ~= eyeResYaw and "" ~= eyeResYaw and nil ~= eyeResPitch and "" ~= eyeResPitch then
    Input.bUseEyeResDirect = true
    Input.EyeResDirectYawPitch = UE.FVector2D(tonumber(eyeResYaw) or 0, tonumber(eyeResPitch) or 0)
  else
    Input.EyeTargetWorldLocation = GetPlayerLookAtPoint(playerTransform, PlayerLookAtHeights.Eye)
  end
  SPPlotActorManager:SetMultiTargetLookAt(PlotHandle, Input)
end

function DebugPlotActor:LoadFacialAnim(handle, path)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  SPPlotActorManager:UTF_LoadAndPlayMouthAnim(tonumber(handle), path, 0.2, 0.2, 0)
end

function DebugPlotActor:StopFacialAnim(handle)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  SPPlotActorManager:UTF_StopMouthAnim(tonumber(handle))
end

function DebugPlotActor:StartProceduralLip(handle, blendInTime)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:StartProceduralLip SPPlotActorManager is nil")
    return
  end
  local ok = SPPlotActorManager:PlotAnim_StartProceduralLip(tonumber(handle), tonumber(blendInTime))
  _SP.Logger.Log(string.format("DebugPlotActor:StartProceduralLip handle=%s blendIn=%s result=%s", tostring(handle), tostring(blendInTime), tostring(ok)))
end

function DebugPlotActor:StopProceduralLip(handle, blendOutTime)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:StopProceduralLip SPPlotActorManager is nil")
    return
  end
  local ok = SPPlotActorManager:PlotAnim_StopProceduralLip(tonumber(handle), tonumber(blendOutTime))
  _SP.Logger.Log(string.format("DebugPlotActor:StopProceduralLip handle=%s blendOut=%s result=%s", tostring(handle), tostring(blendOutTime), tostring(ok)))
end

function DebugPlotActor:StartProceduralLipTypeD(handle, blendInTime)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:StartProceduralLipTypeD SPPlotActorManager is nil")
    return
  end
  local ok = SPPlotActorManager:PlotAnim_StartProceduralLip_TypeD(tonumber(handle), tonumber(blendInTime))
  _SP.Logger.Log(string.format("DebugPlotActor:StartProceduralLipTypeD handle=%s blendIn=%s result=%s", tostring(handle), tostring(blendInTime), tostring(ok)))
end

function DebugPlotActor:StopProceduralLipTypeD(handle, blendOutTime)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:StopProceduralLipTypeD SPPlotActorManager is nil")
    return
  end
  local ok = SPPlotActorManager:PlotAnim_StopProceduralLip_TypeD(tonumber(handle), tonumber(blendOutTime))
  _SP.Logger.Log(string.format("DebugPlotActor:StopProceduralLipTypeD handle=%s blendOut=%s result=%s", tostring(handle), tostring(blendOutTime), tostring(ok)))
end

function DebugPlotActor:SetAdditiveFacePoseCurve(handle, curveName, weight)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:SetAdditiveFacePoseCurve SPPlotActorManager is nil")
    return
  end
  local curveType = UE.FPlotActorAdditiveFacePoseCurveType()
  curveType.ID = curveName
  local curves = UE.TMap(UE.FPlotActorAdditiveFacePoseCurveType(), 0.0)
  curves:Add(curveType, tonumber(weight) or 0.0)
  local ok = SPPlotActorManager:SetAdditiveFacePoseCurves(tonumber(handle), curves)
  _SP.Logger.Log(string.format("DebugPlotActor:SetAdditiveFacePoseCurve handle=%s curve=%s weight=%s result=%s", tostring(handle), tostring(curveName), tostring(weight), tostring(ok)))
end

function DebugPlotActor:ResetAdditiveFacePoseCurves(handle)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:ResetAdditiveFacePoseCurves SPPlotActorManager is nil")
    return
  end
  local ok = SPPlotActorManager:ResetAdditiveFacePoseCurves(tonumber(handle))
  _SP.Logger.Log(string.format("DebugPlotActor:ResetAdditiveFacePoseCurves handle=%s result=%s", tostring(handle), tostring(ok)))
end

function DebugPlotActor:SetCBT3LayeredFeature(b)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:SetCBT3LayeredFeature SPPlotActorManager is nil")
    return
  end
  SPPlotActorManager:SetCBT3LayeredFeatureEnabled("1" == b)
end

function DebugPlotActor:ToggleDebug(b)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  SPPlotActorManager:ToggleDebug("1" == b)
end

function DebugPlotActor:EnableWind(handle, x, y, z, size)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  local v = UE.FVector(tonumber(x), tonumber(y), tonumber(z))
  SPPlotActorManager:OverrideWindFieldForce(tonumber(handle), v, tonumber(size))
end

function DebugPlotActor:DisableWind(handle)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  SPPlotActorManager:ResetWindFieldForce(tonumber(handle))
end

function DebugPlotActor:UTF_ShowLOD(b, Name)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  SPPlotActorManager:UTF_ShowLOD(1 == tonumber(b), tostring(Name))
end

function DebugPlotActor:UTF_TestHit(handle)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  SPPlotActorManager:UTF_TestPlotBeHit(tonumber(handle))
end

function DebugPlotActor:UTF_SpawnItem(handle, id)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  SPPlotActorManager:UTF_SpawnItem(tonumber(id), tonumber(handle))
end

function DebugPlotActor:SetGlobalPlayRate(handle, pr)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:SetGlobalPlayRate SPPlotActorManager is nil")
    return
  end
  local ok = SPPlotActorManager:SetPlotGlobalPlayRate(tonumber(handle), tonumber(pr))
  _SP.Logger.Log(string.format("DebugPlotActor:SetGlobalPlayRate handle=%s PlayRate=%s result=%s", tostring(handle), tostring(pr), tostring(ok)))
end

function DebugPlotActor:PausePlotActor(handle)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:PausePlotActor SPPlotActorManager is nil")
    return
  end
  local ok = SPPlotActorManager:PausePlotActor(tonumber(handle))
  _SP.Logger.Log(string.format("DebugPlotActor:PausePlotActor handle=%s result=%s", tostring(handle), tostring(ok)))
end

function DebugPlotActor:ResumePlotActor(handle)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:ResumePlotActor SPPlotActorManager is nil")
    return
  end
  local ok = SPPlotActorManager:ResumePlotActor(tonumber(handle))
  _SP.Logger.Log(string.format("DebugPlotActor:ResumePlotActor handle=%s result=%s", tostring(handle), tostring(ok)))
end

function DebugPlotActor:SpawnBindingActor(element)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:SpawnBindingActor SPPlotActorManager is nil")
    return
  end
  SPPlotActorManager:UTF_SpawnBindingPlot(tonumber(element), false)
  _SP.Logger.Log(string.format("DebugPlotActor:SpawnBindingActor PlotTypeID=%s, \232\175\183\229\136\183\230\150\176Handle\229\144\142\229\134\141\232\176\131\231\148\168RequestBinding", tostring(element)))
end

function DebugPlotActor:RequestBinding(handle)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:RequestBinding SPPlotActorManager is nil")
    return
  end
  local ok = SPPlotActorManager:UTF_StartBinding(tonumber(handle))
  _SP.Logger.Log(string.format("DebugPlotActor:RequestBinding handle=%s result=%s", tostring(handle), tostring(ok)))
end

function DebugPlotActor:ExitBinding(handle)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:ExitBinding SPPlotActorManager is nil")
    return
  end
  local ok = SPPlotActorManager:UTF_StopBinding(tonumber(handle))
  _SP.Logger.Log(string.format("DebugPlotActor:ExitBinding handle=%s result=%s", tostring(handle), tostring(ok)))
end

function DebugPlotActor:SetRainyWetness(handle, b)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:SetRainyWetness SPPlotActorManager is nil")
    return
  end
  local ok = SPPlotActorManager:SetRainyWetness(tonumber(handle), "1" == b)
  _SP.Logger.Log(string.format("DebugPlotActor:SetRainyWetness handle=%s bWet=%s result=%s", tostring(handle), tostring("1" == b), tostring(ok)))
end

function DebugPlotActor:FadeIn(handle, bInstant)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:FadeIn SPPlotActorManager is nil")
    return
  end
  local ok = SPPlotActorManager:FadeIn(tonumber(handle), "1" == bInstant)
  _SP.Logger.Log(string.format("DebugPlotActor:FadeIn handle=%s bInstant=%s result=%s", tostring(handle), tostring("1" == bInstant), tostring(ok)))
end

function DebugPlotActor:FadeOut(handle, bInstant)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:FadeOut SPPlotActorManager is nil")
    return
  end
  local ok = SPPlotActorManager:FadeOut(tonumber(handle), "1" == bInstant)
  _SP.Logger.Log(string.format("DebugPlotActor:FadeOut handle=%s bInstant=%s result=%s", tostring(handle), tostring("1" == bInstant), tostring(ok)))
end

function DebugPlotActor:SetPlotColorCardID(handle, colorID)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:SetPlotColorCardID SPPlotActorManager is nil")
    return
  end
  local ok = SPPlotActorManager:SetPlotActorColorCardID(tonumber(handle), tonumber(colorID))
  _SP.Logger.Log(string.format("DebugPlotActor:SetPlotColorCardID handle=%s colorID=%s result=%s", tostring(handle), tostring(colorID), tostring(ok)))
end

function DebugPlotActor:GenerateBodyAnimMatrix(typeID, filterState, distance, zOffset)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:GenerateBodyAnimMatrix SPPlotActorManager is nil")
    return
  end
  SPPlotActorManager:UTF_GenerateBodyAnimMatrix(tonumber(typeID), tonumber(distance), tonumber(zOffset), filterState)
  _SP.Logger.Log(string.format("DebugPlotActor:GenerateBodyAnimMatrix typeID=%s filter=%s distance=%s zOffset=%s", tostring(typeID), tostring(filterState), tostring(distance), tostring(zOffset)))
end

function DebugPlotActor:DestroyAnimMatrix(typeID)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:DestroyAnimMatrix SPPlotActorManager is nil")
    return
  end
  SPPlotActorManager:UTF_DestroyAnimMatrix(tonumber(typeID))
  _SP.Logger.Log(string.format("DebugPlotActor:DestroyAnimMatrix typeID=%s", tostring(typeID)))
end

function DebugPlotActor:DestroyAllAnimMatrix()
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:DestroyAllAnimMatrix SPPlotActorManager is nil")
    return
  end
  SPPlotActorManager:UTF_DestroyAllAnimMatrix()
  _SP.Logger.Log("DebugPlotActor:DestroyAllAnimMatrix completed")
end

function DebugPlotActor:CBT3PLOT_PupilAction(handle, action, loop, blendin, scale)
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  local param = UE.FPlotAnimPlayBasicParam()
  param.BlendIn.BlendTime = tonumber(blendin)
  param.PlayWeightScale = tonumber(scale)
  local actionName = UE.FPlotActorPupilActionType()
  actionName.ID = action
  SPPlotActorManager:PlotAnim_PupilAction(tonumber(handle), actionName, param)
end

function DebugPlotActor:SearchPlotIDsByPartConfig(element)
  if not _SP.IsEditor then
    return
  end
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:SearchPlotIDsByPartConfig SPPlotActorManager is nil")
    return
  end
  local path = self.PartConfigPathByName[element]
  if nil == path then
    _SP.Logger.LogWarn(string.format("DebugPlotActor:SearchPlotIDsByPartConfig \230\156\170\230\137\190\229\136\176 PartConfig \232\183\175\229\190\132: %s", tostring(element)))
    return
  end
  self.SelectedPartConfigPath = path
  local PlotIDList = SPPlotActorManager:UTF_FindPlotIDsByPartConfig(path):ToTable()
  local SpawnTable = {
    "PlotActorSystem",
    "Spawn\229\188\149\231\148\168\230\188\148\229\145\152",
    {
      {index = 1, elements = PlotIDList}
    }
  }
  local PartNameList = SPPlotActorManager:UTF_GetPartConfigPartNames(path):ToTable()
  SpawnTable = {
    "PlotActorSystem",
    "\229\161\171\229\133\133State",
    {
      {index = 1, elements = PartNameList}
    }
  }
  _SP.Logger.Log(string.format("DebugPlotActor:SearchPlotIDsByPartConfig PartConfig=%s PlotID\230\149\176=%d Part\230\149\176=%d", tostring(element), #PlotIDList, #PartNameList))
end

function DebugPlotActor:SpawnPlotByRefID(element)
  if not _SP.IsEditor then
    return
  end
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:SpawnPlotByRefID SPPlotActorManager is nil")
    return
  end
  local idType, idStr = element:match("^(%a+):(%d+)")
  if nil == idType then
    _SP.Logger.LogWarn(string.format("DebugPlotActor:SpawnPlotByRefID \233\157\158\230\179\149 Key: %s", tostring(element)))
    return
  end
  local plotID = tonumber(idStr)
  local bSceneNPC = "Scene" == idType
  SPPlotActorManager:UTF_SpawnPlot(plotID, bSceneNPC)
  _SP.Logger.Log(string.format("DebugPlotActor:SpawnPlotByRefID %s:%d bScene=%s", idType, plotID, tostring(bSceneNPC)))
  self:RefreshHandle(0)
end

function DebugPlotActor:FillGroupNamesByPart(element)
  if not _SP.IsEditor then
    return
  end
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:FillGroupNamesByPart SPPlotActorManager is nil")
    return
  end
  if nil == self.SelectedPartConfigPath then
    _SP.Logger.LogWarn("DebugPlotActor:FillGroupNamesByPart \232\175\183\229\133\136\231\130\185\229\135\187\230\144\156\231\180\162\229\188\149\231\148\168ID")
    return
  end
  self.SelectedPartName = element
  local GroupNameList = SPPlotActorManager:UTF_GetPartConfigGroupNames(self.SelectedPartConfigPath, element):ToTable()
  local SpawnTable = {
    "PlotActorSystem",
    "ApplyPartVisibility",
    {
      {index = 2, elements = GroupNameList}
    }
  }
  _SP.Logger.Log(string.format("DebugPlotActor:FillGroupNamesByPart Part=%s Group\230\149\176=%d", tostring(element), #GroupNameList))
end

function DebugPlotActor:ApplyPartGroupVisibility(handle, group)
  if not _SP.IsEditor then
    return
  end
  local SPPlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == SPPlotActorManager then
    _SP.Logger.LogWarn("DebugPlotActor:ApplyPartGroupVisibility SPPlotActorManager is nil")
    return
  end
  if nil == self.SelectedPartName then
    _SP.Logger.LogWarn("DebugPlotActor:ApplyPartGroupVisibility \232\175\183\229\133\136\233\128\154\232\191\135\229\161\171\229\133\133State\233\128\137\229\143\150Part")
    return
  end
  local ok = SPPlotActorManager:UTF_ApplyPartGroupVisibility(tonumber(handle), self.SelectedPartName, group)
  _SP.Logger.Log(string.format("DebugPlotActor:ApplyPartGroupVisibility handle=%s part=%s group=%s result=%s", tostring(handle), tostring(self.SelectedPartName), tostring(group), tostring(ok)))
end

return DebugPlotActor
