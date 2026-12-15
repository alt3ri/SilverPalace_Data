local s_DT_BF_BattleFieldSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_DT_BF_BattleFieldSystem:OnConstruct(WaitingList)
  self.WaitingHandle = nil
  self.DungeonBattleFieldTableContent = {}
  self.MonsterDefineTableContent = {}
  self.BattleAreaID = nil
  self.CPPBattleFieldEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.BattleFieldSystemEvent, self, self.OnBattleFieldEventCallback)
  local DungeonBattleFieldTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TmpDungeonsSummaryTable)
  if nil ~= DungeonBattleFieldTable then
    for k, v in pairs(DungeonBattleFieldTable) do
      self.DungeonBattleFieldTableContent[k] = v
    end
  end
  local MonsterDefine_Table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TmpDungeonsMonsterTable)
  if nil ~= MonsterDefine_Table then
    for k, v in pairs(MonsterDefine_Table) do
      self.MonsterDefineTableContent[k] = v
    end
  end
  self.WaitingHandle = WaitingList:RegisterWaitingList("DungeonTestBattleFieldModule")
end

function s_DT_BF_BattleFieldSystem:OnActive(WaitingList)
  self:BuildBattleAreaConfig()
end

function s_DT_BF_BattleFieldSystem:OnUnInitialize()
  _SP.CppEventCenter:UnRegisterCppEvent(self.CPPBattleFieldEventID)
  self.CPPBattleFieldEventID = nil
end

function s_DT_BF_BattleFieldSystem:OnClear()
  self.DungeonBattleFieldTableContent = {}
  self.MonsterDefineTableContent = {}
  self.WaitingHandle = nil
end

function s_DT_BF_BattleFieldSystem:OnBattleFieldEventCallback(EventParam)
  if 0 == EventParam then
    self:BuildDungeonBattleFieldConfig()
    if self.WaitingHandle ~= nil then
      self.WaitingHandle:OnWaitingOver()
    end
    self.WaitingHandle = nil
  end
end

function s_DT_BF_BattleFieldSystem:BuildDungeonBattleFieldConfig()
  local SystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == SystemManager then
    return
  end
  local battleFieldSystem = SystemManager:GetGameSystem(UE.USPBattleFieldSystem.StaticClass())
  if nil == battleFieldSystem then
    return
  end
  battleFieldSystem:ClearBattleFieldConfigData()
  for BattleFieldID, Content in pairs(self.DungeonBattleFieldTableContent) do
    if nil ~= Content then
      local SpawnDeviceGroupKey = "DungeonTestSpawnDevice_" .. tostring(BattleFieldID)
      local AllWaves = {}
      if nil ~= Content.Wave1 and #Content.Wave1 > 0 then
        table.insert(AllWaves, Content.Wave1)
      end
      if nil ~= Content.Wave2 and #Content.Wave2 > 0 then
        table.insert(AllWaves, Content.Wave2)
      end
      if nil ~= Content.Wave3 and #Content.Wave3 > 0 then
        table.insert(AllWaves, Content.Wave3)
      end
      if nil ~= Content.Wave4 and #Content.Wave4 > 0 then
        table.insert(AllWaves, Content.Wave4)
      end
      if nil ~= Content.Wave5 and #Content.Wave5 > 0 then
        table.insert(AllWaves, Content.Wave5)
      end
      for i = 1, #AllWaves do
        if nil ~= AllWaves[i] then
          local SpawnDeviceGroupArray = UE.TArray(UE.FSPSpawnDeviceGroupTableRow())
          local SpawnDeviceGroup = UE.FSPSpawnDeviceGroupTableRow()
          SpawnDeviceGroup.SpawnDeviceGroupKey = SpawnDeviceGroupKey
          SpawnDeviceGroup.WaveIndex = i
          SpawnDeviceGroup.SpawnDeviceID = BattleFieldID * 10 + i
          SpawnDeviceGroup.RoundType = UE.ESPBattleRoundType.e_roundtype_Common
          local Weights = UE.TArray(UE.FSPBallteMonsterSpawnDeviceWeightItem())
          local MonsterIDs = UE.TArray(UE.FSPMonsterIDStr())
          SpawnDeviceGroup.UseTimes = #AllWaves[i]
          for j = 1, #AllWaves[i] do
            local MonsterDefineID = AllWaves[i][j]
            if nil ~= self.MonsterDefineTableContent then
              local MonsterDefineContent = self.MonsterDefineTableContent[MonsterDefineID]
              if nil ~= MonsterDefineContent then
                local MonsterIDStr = UE.FSPMonsterIDStr()
                MonsterIDStr.MonsterLevel = MonsterDefineContent.MonsterLevel
                MonsterIDStr.AttributeScaleID = MonsterDefineContent.AttributeScaleID
                local AffixListArray = UE.TArray(UE.int32)
                if nil ~= MonsterDefineContent.AffixID then
                  for k = 1, #MonsterDefineContent.AffixID do
                    AffixListArray:Add(MonsterDefineContent.AffixID[k])
                  end
                end
                MonsterIDStr.AffixList = AffixListArray
                MonsterIDStr.MonsterID = MonsterDefineContent.MonsterID
                MonsterIDStr.SpawnGroup.ID = "SpawnPosition" .. tostring(MonsterDefineContent.Coordinate)
                MonsterIDs:Add(MonsterIDStr)
              end
            end
          end
          battleFieldSystem:AddSpawnDeviceConfig(SpawnDeviceGroup.SpawnDeviceID, UE.ESPDeviceSpawnRule.Sequence, Weights, MonsterIDs)
          SpawnDeviceGroupArray:Add(SpawnDeviceGroup)
          battleFieldSystem:AddSpawnDeviceGroupConfig(SpawnDeviceGroup.SpawnDeviceGroupKey, i, SpawnDeviceGroupArray)
        end
      end
      local CommonBattleField = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
      if nil ~= CommonBattleField then
        local BattleFieldConfig = {}
        BattleFieldConfig.ID = BattleFieldID
        BattleFieldConfig.BattleType = _SP.DataManager.DataEnumTypeConfig.BattleTypeEnum.Normal
        BattleFieldConfig.BattleSubType = _SP.DataManager.DataEnumTypeConfig.BattleSubTypeEnum.Default
        BattleFieldConfig.BattleMode = _SP.DataManager.DataEnumTypeConfig.BattleModeEnum.Default
        BattleFieldConfig.AITemplate = 1002
        BattleFieldConfig.AITemplateParamID = 0
        BattleFieldConfig.DataAssetPath = "/Game/LogicRes/Configs/DataAsset/DA_DefaultBattleFieldConfig.DA_DefaultBattleFieldConfig"
        BattleFieldConfig.WaveRule = _SP.DataManager.DataEnumTypeConfig.BattleLevelWaveRuleEnum.ByRound
        BattleFieldConfig.SpawnDeviceGroupKey = SpawnDeviceGroupKey
        BattleFieldConfig.GroupAI = 0
        BattleFieldConfig.TODIntense = 0
        BattleFieldConfig.BattleAudio = 0
        BattleFieldConfig.SpecialID = 0
        BattleFieldConfig.AffixIDList = {}
        BattleFieldConfig.AttributeScaleID = -1
        BattleFieldConfig.MonsterLevelID = -1
        BattleFieldConfig.DistrictLevelEnabled = 0
        CommonBattleField:AddBattleFieldConfigData(BattleFieldID, BattleFieldConfig)
      end
    end
  end
end

function s_DT_BF_BattleFieldSystem:RefreshDefaultStableGrids(BattleAreaSystem)
  local StableGridConfig = self.ParentSubModule.SubModuleConfig.StableGridConfig
  local EmptyStableGridCells = UE.TArray(UE.FBox2D())
  local AINavConfig = UE.FSPGameBattleAreaAINavConfig()
  AINavConfig.StableGridOrigin = StableGridConfig.Origin
  AINavConfig.StableGridSize = StableGridConfig.GridSize
  AINavConfig.StableGridResolution = StableGridConfig.Resolution
  AINavConfig.StableGridCells = EmptyStableGridCells
  AINavConfig.StableGridsData = ""
  AINavConfig.StableGridsDataUncompressedSize = 0
  AINavConfig.GridBuildingFilterMaxHeight = StableGridConfig.BuildingFilterMaxHeight
  AINavConfig.GridBuildingFilterMinHeight = StableGridConfig.InBuildingFilterMinHeight
  AINavConfig.bFaceToPlayer = true
  BattleAreaSystem:RefreshBattleAreaStableGrids(self.BattleAreaID, AINavConfig)
end

function s_DT_BF_BattleFieldSystem:BuildBattleAreaConfig()
  local GameInstance = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameInstance then
    return
  end
  local BattleAreaSystem = GameInstance:GetGameSystem(UE.USPGameBattleAreaSystem.StaticClass())
  if nil == BattleAreaSystem then
    return
  end
  BattleAreaSystem:SetBattleAreaSandboxEnabled(true)
  local BattleAreaConfig = self.ParentSubModule.SubModuleConfig.BattleAreaConfig
  local CenterX, CenterY, CenterZ
  if BattleAreaSystem:GetBattleFieldID(BattleAreaConfig.PreferredID) > 0 then
    self.BattleAreaID = BattleAreaConfig.PreferredID
    local BattleAreaTransform = BattleAreaSystem:GetBattleAreaTransform(self.BattleAreaID)
    CenterX = BattleAreaTransform.Translation.X
    CenterY = BattleAreaTransform.Translation.Y
    CenterZ = BattleAreaTransform.Translation.Z
  else
    self.BattleAreaID = BattleAreaConfig.FallbackID
    _SP.Logger.LogWarn(string.format("[DungeonTest]:BattleArea %s is not configured, fallback to %s", tostring(BattleAreaConfig.PreferredID), tostring(self.BattleAreaID)))
    if BattleAreaSystem:GetBattleFieldID(self.BattleAreaID) <= 0 then
      _SP.Logger.LogWarn(string.format("[DungeonTest]:Fallback BattleArea %s is not configured either", tostring(self.BattleAreaID)))
    end
    self:RefreshDefaultStableGrids(BattleAreaSystem)
    local Origin = self.ParentSubModule.SubModuleConfig.StableGridConfig.Origin
    CenterX = Origin.X
    CenterY = Origin.Y
    CenterZ = Origin.Z
  end
  local SpawnPositions = UE.TArray(UE.FSPGameBattleAreaNormalBornPointConfig())
  local AllSpawnPositions = UE.TArray(UE.AActor)
  UE.UGameplayStatics.GetAllActorsWithTag(_SP.GetWorld(), "SpawnPosition", AllSpawnPositions)
  for i = 1, AllSpawnPositions:Num() do
    local SpawnActor = AllSpawnPositions:Get(i)
    if nil ~= SpawnActor then
      local Location = SpawnActor:K2_GetActorLocation()
      local SpawnPosition = UE.FSPGameBattleAreaNormalBornPointConfig()
      SpawnPosition.NormalBornPointTransform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(Location.X, Location.Y, Location.Z), _SP.BaseType.FRotator:new(0, 0, 0))
      SpawnPosition.MaxTimes = 1
      SpawnPosition.Requirement = UE.ESPMonsterSpawnPositionRequirement.e_mspr_Any
      SpawnPosition.SpawnGroups = UE.TArray(UE.FSPMonsterSpawnGroupID())
      local SpawnGroupID = UE.FSPMonsterSpawnGroupID()
      SpawnGroupID.ID = "SpawnPosition" .. tostring(i)
      SpawnPosition.SpawnGroups:Add(SpawnGroupID)
      SpawnPosition.SpawnRange = 100
      SpawnPosition.CapsuleRadius = 100
      SpawnPosition.CapsuleHalfHeight = 88
      SpawnPosition.SpawnCD = 0
      SpawnPosition.FixSpawnLocation = true
      SpawnPositions:Add(SpawnPosition)
    end
  end
  local MaxPosNum = 10 - SpawnPositions:Num()
  if MaxPosNum > 0 then
    for i = 1, MaxPosNum do
      local SpawnPosition = UE.FSPGameBattleAreaNormalBornPointConfig()
      local radius = 1000
      local angle = (i - 1) * (2 * math.pi / MaxPosNum)
      local x = CenterX + math.cos(angle) * radius
      local y = CenterY + math.sin(angle) * radius
      local Transform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(x, y, CenterZ + 50), _SP.BaseType.FRotator:new(0, 0, 0))
      SpawnPosition.NormalBornPointTransform = Transform
      SpawnPosition.MaxTimes = 1
      SpawnPosition.Requirement = UE.ESPMonsterSpawnPositionRequirement.e_mspr_Any
      SpawnPosition.SpawnGroups = UE.TArray(UE.FSPMonsterSpawnGroupID())
      local SpawnGroupID = UE.FSPMonsterSpawnGroupID()
      SpawnGroupID.ID = "SpawnPosition" .. tostring(10 - (i - 1))
      SpawnPosition.SpawnGroups:Add(SpawnGroupID)
      SpawnPosition.SpawnRange = 100
      SpawnPosition.CapsuleRadius = 100
      SpawnPosition.CapsuleHalfHeight = 88
      SpawnPosition.SpawnCD = 0
      SpawnPosition.FixSpawnLocation = true
      SpawnPositions:Add(SpawnPosition)
    end
  end
  BattleAreaSystem:RefreshBattleAreaSpawnPositions(self.BattleAreaID, SpawnPositions)
end

return s_DT_BF_BattleFieldSystem
