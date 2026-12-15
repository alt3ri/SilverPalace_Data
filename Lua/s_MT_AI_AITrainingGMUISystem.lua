local s_MT_AI_AITrainingGMUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ENPCDebugCommand = UE.ENPCDebugCommand
local NPC_DEBUG_GM_NAME = "NPC\232\176\131\232\175\149\229\156\186"

function s_MT_AI_AITrainingGMUISystem:OnConstruct(waitingList)
end

function s_MT_AI_AITrainingGMUISystem:OnInitialize(waitingList)
  self.AITrainingSystem = self.ParentSubModule:GetSubModuleSystem("AITrainingSystem")
  if self.AITrainingSystem == nil then
    _SP.Logger.LogWarn(string.format("s_MT_AI_AITrainingGMUISystem:OnInitialize GetAITrainingSystem not found"))
  end
  self.RoleSubModule = self:GetOtherSubModule("RoleManager")
  if nil == self.RoleSubModule then
    _SP.Logger.LogWarn(string.format("s_MT_AI_AITrainingGMUISystem:OnInitialize GetRoleSubModule not found"))
  end
  self:ResetGMInfo()
end

function s_MT_AI_AITrainingGMUISystem:OnActive()
  self:InitGMInfo()
end

function s_MT_AI_AITrainingGMUISystem:OnClear(waitingList)
  self:ResetGMInfo()
end

function s_MT_AI_AITrainingGMUISystem:OnUnInitialize()
end

function s_MT_AI_AITrainingGMUISystem:InitMonsterDebugData()
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:InitBattleMonsterConfig()
  end
end

function s_MT_AI_AITrainingGMUISystem:OnCoreTick(DeltaTime)
  local GMModule = self:GetOtherSubModule("GMSubModule")
  if not GMModule then
    return
  end
  local MainTabName = GMModule:GetDebugPanelMainTabName()
  if MainTabName == NPC_DEBUG_GM_NAME then
    self:UpdateMapPoints()
    self:UpdateSelectMonsterUI()
  end
end

function s_MT_AI_AITrainingGMUISystem:InitGMInfo()
  if self.AITrainingSystem == nil then
    _SP.Logger.LogWarn(string.format("s_MT_AI_AITrainingGMUISystem:InitGMInfo AITrainingSystem is nil"))
    return
  end
  self:InitMonsterDebugData()
  local gridInfo, birthPos = self.AITrainingSystem:GetDebugMapInitData()
  self:InitDebugMap(gridInfo, birthPos)
  local MonsterInstanceList = self.AITrainingSystem:GetMonsterArcheTypeList()
  local BattleMonsterComboBox = {
    type = "combobox",
    elements = MonsterInstanceList,
    searchbox = true
  }
  local InputData_MonsterLevel = {
    type = "input",
    hinttext = "\231\173\137\231\186\167(\233\187\152\232\174\1641)",
    width = 300
  }
  local InputData_MonsterInstanceID = {
    type = "input",
    hinttext = "\230\128\170\231\137\169\229\174\158\228\190\139ID",
    width = 300
  }
  local InputData_TeamID = {
    type = "input",
    hinttext = "\229\176\143\233\152\159ID",
    width = 300
  }
  local BattleMonsterUidList = {}
  local InputData_AffixID = {
    type = "input",
    hinttext = "AffixID",
    width = 400
  }
  local BodyPartDeathSkillComboBox = {
    type = "combobox",
    elements = {}
  }
  local tbElementStateConfig = self.AITrainingSystem:GetGMElementStateConfig()
  local elements = {}
  for _, cfg in ipairs(tbElementStateConfig) do
    table.insert(elements, cfg.name)
  end
  local ElementStateComboBox = {type = "combobox", elements = elements}
  local InputData_SkillIndex = {
    type = "input",
    hinttext = "Index(\233\187\152\232\174\1641)",
    width = 200
  }
  local InputData_LoopCount = {
    type = "input",
    hinttext = "\229\190\170\231\142\175\230\172\161\230\149\176(\233\187\152\232\174\164\230\151\160\233\153\144)",
    width = 200
  }
  local InputData_LoopInterval = {
    type = "input",
    hinttext = "\229\190\170\231\142\175\233\151\180\233\154\148(\233\187\152\232\174\1645s)",
    width = 200
  }
  local SkillGroupComboBox = {
    type = "combobox",
    elements = {}
  }
  local DebugUIConfig = {
    {
      name = "\233\148\129\230\153\149\231\156\169\229\128\188",
      callback = self.GMSetLockStunValue
    },
    {
      name = "\233\148\129\230\153\149\231\156\169",
      callback = self.GMSetDisableStun
    },
    {
      name = "\229\188\128\229\144\175\230\151\160\230\149\140",
      callback = self.GMSetInvincible
    },
    {
      name = "\230\152\190\231\164\186\228\188\164\229\174\179\231\187\159\232\174\161",
      callback = self.GMShowDamageInfo
    },
    {
      name = "\230\152\190\231\164\186\229\177\158\230\128\167\228\191\161\230\129\175",
      callback = self.GMShowAttributeInfo
    }
  }
  for _, cfg in ipairs(DebugUIConfig) do
  end
  local ChangeAttributeText = "\229\177\158\230\128\167\230\155\180\230\148\185"
  local tbAttributeConfig = self.AITrainingSystem:GetGMEditableAttributeConfig()
  local elements = {}
  for _, cfg in ipairs(tbAttributeConfig) do
    table.insert(elements, cfg.name)
  end
  local AttributeComboBox = {type = "combobox", elements = elements}
  local InputData_ChangeValue = {
    type = "input",
    hinttext = "Value",
    width = 300
  }
  local CharacterIDList = self.AITrainingSystem:GetAttackInfoCharacterIDList()
  local DefaultCharacterID = CharacterIDList and CharacterIDList[1] or nil
  local CharacterAttackComboBox = {
    type = "combobox",
    elements = CharacterIDList,
    value = nil ~= DefaultCharacterID and tostring(DefaultCharacterID) or nil
  }
  self.tbHitConfig = {
    {
      name = "\230\158\129\232\189\187\230\148\187\229\135\187",
      HitType = UE.ESP_HitType.BULLET
    },
    {
      name = "\232\189\187\230\148\187\229\135\187",
      HitType = UE.ESP_HitType.LIGHT
    },
    {
      name = "\233\135\141\230\148\187\229\135\187",
      HitType = UE.ESP_HitType.HEAVY
    },
    {
      name = "\230\181\174\231\169\186\230\148\187\229\135\187",
      HitType = UE.ESP_HitType.FLOAT
    },
    {
      name = "\228\184\139\231\160\184\229\128\146\229\156\176",
      HitType = UE.ESP_HitType.DOWN
    },
    {
      name = "\229\135\187\233\163\158\230\148\187\229\135\187",
      HitType = UE.ESP_HitType.KNOCK
    },
    {
      name = "\228\184\139\231\160\184\229\143\141\229\188\185",
      HitType = UE.ESP_HitType.BOUNCE
    },
    {
      name = "\232\189\187\229\140\150\232\167\163\230\148\187\229\135\187",
      HitType = UE.ESP_HitType.STEPCOUNTER
    },
    {
      name = "\233\135\141\229\140\150\232\167\163\230\148\187\229\135\187",
      HitType = UE.ESP_HitType.STEPCOUNTERSP
    }
  }
  self.AITrainingSystem:SetSelectAttackCharacterID(DefaultCharacterID)
  local AttackInfoIDList = self.AITrainingSystem:GetAttackInfoIDListByCharacter(DefaultCharacterID)
  for _, cfg in ipairs(self.tbHitConfig) do
    local AttackInfoID = AttackInfoIDList and AttackInfoIDList[cfg.HitType] or -1
    local InputData_HitID = {
      type = "input",
      hinttext = "AttackInfoID",
      value = AttackInfoID > 0 and tostring(AttackInfoID) or "",
      width = 400
    }
  end
  self:LayoutGMControls()
end

function s_MT_AI_AITrainingGMUISystem:LayoutGMControls()
  local boxcontent_GroupAI = {
    "StartGroupAI",
    "StopGroupAI",
    "OpenAITreeAsset"
  }
  local scrollboxinfo_GroupAI = {
    type = "scrollbox",
    orientation = "horizontal",
    content = boxcontent_GroupAI
  }
  local boxcontent_Move = {
    "StrafeMove",
    "TPSMove",
    "StopMove"
  }
  local scrollboxinfo_Move = {
    type = "scrollbox",
    orientation = "horizontal",
    content = boxcontent_Move
  }
  local boxcontent_Element = {
    "\232\167\166\229\143\145\229\133\131\231\180\160\229\188\130\229\184\184",
    "\231\167\187\233\153\164\229\133\131\231\180\160\229\188\130\229\184\184"
  }
  local scrollboxinfo_Element = {
    type = "scrollbox",
    orientation = "horizontal",
    content = boxcontent_Element
  }
  local boxcontent_Checkbox = {
    "\233\148\129\230\153\149\231\156\169\229\128\188",
    "\233\148\129\230\153\149\231\156\169",
    "\229\188\128\229\144\175\230\151\160\230\149\140",
    "\230\152\190\231\164\186\228\188\164\229\174\179\231\187\159\232\174\161",
    "\230\152\190\231\164\186\229\177\158\230\128\167\228\191\161\230\129\175"
  }
  local scrollboxinfo_Checkbox = {
    type = "scrollbox",
    orientation = "horizontal",
    content = boxcontent_Checkbox
  }
  local boxcontent_Hit1 = {
    "\230\158\129\232\189\187\230\148\187\229\135\187",
    "\232\189\187\230\148\187\229\135\187",
    "\233\135\141\230\148\187\229\135\187"
  }
  local scrollboxinfo_Hit1 = {
    type = "scrollbox",
    orientation = "horizontal",
    content = boxcontent_Hit1
  }
  local boxcontent_Hit2 = {
    "\230\181\174\231\169\186\230\148\187\229\135\187",
    "\228\184\139\231\160\184\229\128\146\229\156\176",
    "\229\135\187\233\163\158\230\148\187\229\135\187"
  }
  local scrollboxinfo_Hit2 = {
    type = "scrollbox",
    orientation = "horizontal",
    content = boxcontent_Hit2
  }
  local boxcontent_Hit3 = {
    "\228\184\139\231\160\184\229\143\141\229\188\185",
    "\232\189\187\229\140\150\232\167\163\230\148\187\229\135\187",
    "\233\135\141\229\140\150\232\167\163\230\148\187\229\135\187"
  }
  local scrollboxinfo_Hit3 = {
    type = "scrollbox",
    orientation = "horizontal",
    content = boxcontent_Hit3
  }
  local boxcontent_AllButton = {
    "\231\148\159\230\136\144\229\142\159\229\158\139\230\128\170",
    "\231\148\159\230\136\144\229\174\158\228\190\139\230\128\170",
    "\231\148\159\230\136\144\229\176\143\233\152\159\230\128\170\231\137\169",
    "SelectMonster",
    "\230\183\187\229\138\160\232\175\141\231\188\128",
    "scrollboxinfo_GroupAI",
    "scrollboxinfo_Move",
    "ResetMonsterPosition",
    "DestroyMonster",
    "\233\131\168\228\189\141\230\173\187\228\186\161",
    "\230\140\135\229\174\154\229\133\131\231\180\160\230\173\187\228\186\161",
    "scrollboxinfo_Element",
    "\233\135\138\230\148\190\230\138\128\232\131\189",
    "\233\135\138\230\148\190\230\138\128\232\131\189(\232\167\132\229\136\153\233\135\138\230\148\190\230\163\128\230\181\139)",
    "StopMonsterSkill",
    "scrollboxinfo_Checkbox",
    "\229\177\158\230\128\167\230\155\180\230\148\185",
    "\230\140\135\229\174\154\232\167\146\232\137\178\230\148\187\229\135\187",
    "scrollboxinfo_Hit1",
    "scrollboxinfo_Hit2",
    "scrollboxinfo_Hit3"
  }
  local scrollboxinfo_AllButton = {
    type = "scrollbox",
    orientation = "vertical",
    content = boxcontent_AllButton
  }
  local boxcontent = {
    "Map",
    "scrollboxinfo_AllButton"
  }
  local scrollboxinfo = {
    type = "scrollbox",
    orientation = "horizontal",
    content = boxcontent
  }
end

function s_MT_AI_AITrainingGMUISystem:UpdateSelectMonsterUI()
  local System = self.AITrainingSystem
  if not System or not System:IsMonsterListDirty() then
    return
  end
  local SelectValue = "options"
  local SelectMonsterUid = System:GetSelectMonsterUid()
  if SelectMonsterUid and SelectMonsterUid > 0 then
    SelectValue = tostring(SelectMonsterUid)
  end
  System:ChangeMonsterListDirtyState(false)
  if System:IsSelectMonsterUidChanged() then
    self:UpdateSkillAndBodyPartUI()
    System:ChangeSelectMonsterUidChangedState(false)
  end
end

function s_MT_AI_AITrainingGMUISystem:UpdateMapPoints()
  self:UpdatePlayerMapPoint()
  self:UpdateMonsterMapPoints()
end

function s_MT_AI_AITrainingGMUISystem:UpdatePlayerMapPoint()
  if not self.RoleSubModule then
    return
  end
  local X, Y = self.RoleSubModule:GetCharacterLocation()
  local EditPoint_Role = {
    id = self.Role_PointID,
    type = "edit",
    pos = UE.FVector2D(X, Y),
    color = UE.FLinearColor(0, 1, 0, 1)
  }
end

function s_MT_AI_AITrainingGMUISystem:UpdateMonsterMapPoints()
  local System = self.AITrainingSystem
  if not System then
    return
  end
  local BattleMonsterUidList = System:GetBattleMonsterUidList()
  local CurUIDs = {}
  for _, UID in ipairs(BattleMonsterUidList) do
    CurUIDs[UID] = true
  end
  for UID, _ in pairs(self.MapMonsterUIDs) do
    if not CurUIDs[UID] then
      self.MapMonsterUIDs[UID] = nil
    end
  end
  for _, UID in ipairs(BattleMonsterUidList) do
    local pos2D = System:GetMonsterMapPos(UID)
    if pos2D then
      self.MapMonsterUIDs[UID] = true
    end
  end
end

function s_MT_AI_AITrainingGMUISystem:UpdateSkillAndBodyPartUI()
  local System = self.AITrainingSystem
  if not System then
    return
  end
  local ArcheTypeID = System:GetSelectMonsterArcheTypeID() or 0
  self:RefreshMonsterBodyPartUI(ArcheTypeID)
  self:RefreshMonsterSkillUI(ArcheTypeID)
end

function s_MT_AI_AITrainingGMUISystem:RefreshMonsterSkillUI(ArcheTypeID)
  local System = self.AITrainingSystem
  if not System then
    return
  end
  local SkillList = {}
  if ArcheTypeID and ArcheTypeID > 0 then
    SkillList = System:GetBattleMonsterSkillList(ArcheTypeID)
  end
  local editData = {
    {index = 1, elements = SkillList}
  }
end

function s_MT_AI_AITrainingGMUISystem:RefreshMonsterBodyPartUI(ArcheTypeID)
  local System = self.AITrainingSystem
  if not System then
    return
  end
  local BodyPartList = {}
  if ArcheTypeID and ArcheTypeID > 0 then
    BodyPartList = System:GetBattleMonsterBodyPartList(ArcheTypeID)
  end
end

function s_MT_AI_AITrainingGMUISystem:InitDebugMap(WorldGridInfo, DefaultBirthPosition)
  if nil == WorldGridInfo or nil == DefaultBirthPosition then
    return
  end
  local WorldGridLeftX = WorldGridInfo.WorldOrigin.X + WorldGridInfo.Resolution.X * 0.5
  local WorldGridLeftY = WorldGridInfo.WorldOrigin.Y - WorldGridInfo.Resolution.Y * 0.5
  local WorldGridRightX = WorldGridInfo.WorldOrigin.X - WorldGridInfo.Resolution.X * 0.5
  local WorldGridRightY = WorldGridInfo.WorldOrigin.Y + WorldGridInfo.Resolution.Y * 0.5
  local maxMapSize = UE.FVector2D(1000, 1000)
  local worldWidth = WorldGridLeftX - WorldGridRightX
  local worldHeight = WorldGridRightY - WorldGridLeftY
  local scaleX = maxMapSize.X / worldWidth
  local scaleY = maxMapSize.Y / worldHeight
  local scale = math.min(scaleX, scaleY)
  local mapinfo = {
    minpos = UE.FVector2D(WorldGridLeftX, WorldGridLeftY),
    maxpos = UE.FVector2D(WorldGridRightX, WorldGridRightY),
    callobject = self,
    onmousedown = self.OnSelectMapPoint,
    color = UE.FLinearColor(0, 0, 0, 1),
    mapsize = UE.FVector2D(worldWidth * scale, worldHeight * scale)
  }
  self.BirthPos2D = UE.FVector2D(DefaultBirthPosition.X, DefaultBirthPosition.Y)
  self.HasNewBirthPos = false
  self.BirthPos_PointID = 0
  local AddPoint = {
    id = self.BirthPos_PointID,
    type = "add",
    pos = self.BirthPos2D,
    color = UE.FLinearColor(1, 1, 0, 1)
  }
  self.Role_PointID = 1
  local AddPoint_Role = {
    id = self.Role_PointID,
    type = "add",
    pos = UE.FVector2D(WorldGridInfo.WorldOrigin.X, WorldGridInfo.WorldOrigin.Y),
    color = UE.FLinearColor(0, 1, 0, 1)
  }
end

function s_MT_AI_AITrainingGMUISystem:OnSelectMapPoint(id, pos, color)
  self.BirthPos2D = pos
  self.HasNewBirthPos = true
  local editpoint = {
    id = self.BirthPos_PointID,
    type = "edit",
    pos = pos,
    color = UE.FLinearColor(1, 1, 0, 1)
  }
  if self.BirthPos_PointID == id then
    return
  end
  local removepoint = {id = id, type = "remove"}
end

function s_MT_AI_AITrainingGMUISystem:ResetGMInfo()
  self.MapMonsterUIDs = {}
end

function s_MT_AI_AITrainingGMUISystem:GMSpawnMonster(MonsterArcheTypeID, Level)
  if self.AITrainingSystem ~= nil then
    local BirthPos
    if self.HasNewBirthPos then
      BirthPos = self.BirthPos2D
      self.HasNewBirthPos = false
    end
    self.AITrainingSystem:SpawnMonster(MonsterArcheTypeID, Level, BirthPos, false)
  end
end

function s_MT_AI_AITrainingGMUISystem:GMSpawnMonsterInstance(MonsterInstanceID, Level)
  if self.AITrainingSystem ~= nil then
    local BirthPos
    if self.HasNewBirthPos then
      BirthPos = self.BirthPos2D
      self.HasNewBirthPos = false
    end
    self.AITrainingSystem:SpawnMonster(MonsterInstanceID, Level, BirthPos, true)
  end
end

function s_MT_AI_AITrainingGMUISystem:GMSpawnMonsterTeam(TeamID)
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:SpawnMonsterTeam(TeamID)
  end
end

local SelectMonsterUid

function s_MT_AI_AITrainingGMUISystem:GMSelectMonster(MonsterUid)
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:SelectMonster(MonsterUid)
    SelectMonsterUid = MonsterUid
    if self.AITrainingSystem:IsSelectMonsterUidChanged() then
      self:UpdateSkillAndBodyPartUI()
      self.AITrainingSystem:ChangeSelectMonsterUidChangedState(false)
    end
  end
end

function s_MT_AI_AITrainingGMUISystem:GMAddAffix(InAffixID)
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:AddAffix(InAffixID)
  end
end

function s_MT_AI_AITrainingGMUISystem:GMStartGroupAI()
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:StartGroupAI()
  end
end

function s_MT_AI_AITrainingGMUISystem:GMStopGroupAI()
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:StopGroupAI()
  end
end

function s_MT_AI_AITrainingGMUISystem:GMOpenGroupAITreeAsset()
  if _SP.IsEditor then
    UE.UAIEditorFunctionUtils.OpenAIAssetEditor_CPP(_SP.GetWorld(), SelectMonsterUid)
  end
end

function s_MT_AI_AITrainingGMUISystem:GMStrafeMove()
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:StrafeMove()
  end
end

function s_MT_AI_AITrainingGMUISystem:GMTPSMove()
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:TPSMove()
  end
end

function s_MT_AI_AITrainingGMUISystem:GMStopMove()
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:StopMove()
  end
end

function s_MT_AI_AITrainingGMUISystem:GMResetMonsterPosition()
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:ResetMonsterPosition()
  end
end

function s_MT_AI_AITrainingGMUISystem:GMRecycleMonster()
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:RecycleMonster()
  end
end

function s_MT_AI_AITrainingGMUISystem:GMMonsterBodyPartDeath(BodyPartID)
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:MonsterBodyPartDeath(BodyPartID)
  end
end

function s_MT_AI_AITrainingGMUISystem:GMMonsterDeathByElement(ElementName)
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:MonsterDeathByElement(ElementName)
  end
end

function s_MT_AI_AITrainingGMUISystem:GMMonsterAddElement(ElementName)
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:MonsterAddElement(ElementName)
  end
end

function s_MT_AI_AITrainingGMUISystem:GMMonsterRemoveElement(ElementName)
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:MonsterRemoveElement(ElementName)
  end
end

function s_MT_AI_AITrainingGMUISystem:GMReleaseMonsterSkill(SkillGroupID, SkillIndex, LoopNum, LoopInterval)
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:ReleaseMonsterSkill(SkillGroupID, SkillIndex, LoopNum, LoopInterval)
  end
end

function s_MT_AI_AITrainingGMUISystem:GMReleaseMonsterSkillByCheckRule(SkillGroupID, SkillIndex, LoopNum, LoopInterval)
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:ReleaseMonsterSkillByCheckRule(SkillGroupID, SkillIndex, LoopNum, LoopInterval)
  end
end

function s_MT_AI_AITrainingGMUISystem:GMStopReleaseMonsterSkill()
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:StopReleaseMonsterSkill()
  end
end

function s_MT_AI_AITrainingGMUISystem:GMSetLockStunValue(state)
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:SetLockStunValue(state)
  end
end

function s_MT_AI_AITrainingGMUISystem:GMSetDisableStun(state)
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:SetDisableStun(state)
  end
end

function s_MT_AI_AITrainingGMUISystem:GMSetInvincible(state)
  if self.AITrainingSystem ~= nil then
    self.AITrainingSystem:SetInvincible(state)
  end
end

function s_MT_AI_AITrainingGMUISystem:GMSelectAttackCharacter(CharacterID)
  if self.AITrainingSystem == nil then
    return
  end
  self.AITrainingSystem:SetSelectAttackCharacterID(CharacterID)
  local AttackInfoIDList = self.AITrainingSystem:GetAttackInfoIDListByCharacter(CharacterID)
  for _, cfg in ipairs(self.tbHitConfig) do
    local AttackInfoID = AttackInfoIDList and AttackInfoIDList[cfg.HitType] or -1
    local AttackInfo = {
      NPC_DEBUG_GM_NAME,
      cfg.name,
      {
        {
          index = 1,
          value = tostring(AttackInfoID)
        }
      }
    }
  end
end

function s_MT_AI_AITrainingGMUISystem:GMTriggerMonsterHit(InAttackID)
  if _SP.IsEditor and self.AITrainingSystem ~= nil then
    self.AITrainingSystem:TriggerMonsterHit(InAttackID)
  end
end

function s_MT_AI_AITrainingGMUISystem:GMShowDamageInfo(state)
  if _SP.IsEditor and self.AITrainingSystem ~= nil then
    self.AITrainingSystem:ShowDamageInfo(state)
  end
end

function s_MT_AI_AITrainingGMUISystem:GMShowAttributeInfo(state)
  if _SP.IsEditor and self.AITrainingSystem ~= nil then
    self.AITrainingSystem:ShowAttributeInfo(state)
  end
end

function s_MT_AI_AITrainingGMUISystem:GMChangeMonsterAttribute(AttributeName, Value)
  if _SP.IsEditor and self.AITrainingSystem ~= nil then
    self.AITrainingSystem:ChangeMonsterAttribute(AttributeName, Value)
  end
end

return s_MT_AI_AITrainingGMUISystem
