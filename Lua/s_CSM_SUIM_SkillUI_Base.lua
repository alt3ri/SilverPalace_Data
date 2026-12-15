local s_CSM_SUIM_SkillUI_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local WIDGET_TYPE_TO_SEMANTIC = {
  UMG_SkillBar = "EnergyPercentUI",
  UMG_Crosshair = "CrosshairUI",
  UMG_ExtraEffect = "ExtraEffectUI",
  UMG_LockMark = "LockMarkUI",
  UMG_UltimateCustom = "UltimateCustomUI",
  UMG_SkillCues = "SkillCues"
}

function s_CSM_SUIM_SkillUI_Base:OnConstruct()
  self.ControllerList = {}
  self.LoadHandles = {}
  self.UMG_NameType = {}
end

function s_CSM_SUIM_SkillUI_Base:OnInitialize()
  self.ControllerList = {}
  self.LoadHandles = {}
end

function s_CSM_SUIM_SkillUI_Base:OnUnInitialize()
end

function s_CSM_SUIM_SkillUI_Base:SetUIOpen(IsOpen)
  if self.IsOpen == nil then
    self.IsOpen = false
  end
  if self.IsOpen == IsOpen then
    return
  end
  self.IsOpen = IsOpen
  if not self:CheckWidgetLoaded() then
    return
  end
  self:OpenAllUI()
end

function s_CSM_SUIM_SkillUI_Base:OpenAllUI()
  if not self.IsOpen then
    if self.UMG_NameType.CrosshairUI then
      self.ParentSubModule:CloseWidget(self.UMG_NameType.CrosshairUI)
    end
    if self.UMG_NameType.EnergyPercentUI then
      self.ParentSubModule:CloseWidget(self.UMG_NameType.EnergyPercentUI)
    end
    if self.UMG_NameType.ExtraEffectUI then
      self.ParentSubModule:CloseWidget(self.UMG_NameType.ExtraEffectUI)
    end
    if self.UMG_NameType.LockMarkUI then
      self.ParentSubModule:CloseWidget(self.UMG_NameType.LockMarkUI)
    end
  else
    if self.UMG_NameType.EnergyPercentUI then
      self.ParentSubModule:OpenWidget(self.UMG_NameType.EnergyPercentUI)
    end
    if self.UMG_NameType.CrosshairUI then
      self.ParentSubModule:OpenWidget(self.UMG_NameType.CrosshairUI)
    end
    if self.UMG_NameType.ExtraEffectUI then
      self.ParentSubModule:OpenWidget(self.UMG_NameType.ExtraEffectUI)
    end
    if self.UMG_NameType.LockMarkUI then
      self.ParentSubModule:OpenWidget(self.UMG_NameType.LockMarkUI)
    end
  end
end

function s_CSM_SUIM_SkillUI_Base:IsInShowWorldState()
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  local StateShowTab = self:GetTableReader():GetShowWorldState()
  return true == StateShowTab[WorldState]
end

function s_CSM_SUIM_SkillUI_Base:SetBackstageUIOpen(bOpen)
  local CuesName = self.UMG_NameType.SkillCues
  if not CuesName or not self.ControllerList[CuesName] then
    return
  end
  if bOpen then
    self.ParentSubModule:OpenWidget(CuesName)
  else
    self.ParentSubModule:CloseWidget(CuesName)
  end
end

function s_CSM_SUIM_SkillUI_Base:UpdateEnergyInfoByTick(CharacterInfo)
end

function s_CSM_SUIM_SkillUI_Base:UpdateBackstageTick(InstID, CharacterInfo, TickDeltaTime)
end

function s_CSM_SUIM_SkillUI_Base:CheckSkillCanBeUsed(needCost)
  return true
end

function s_CSM_SUIM_SkillUI_Base:ShowCrosshair(bHas, bSame)
  if not self.UMG_NameType.CrosshairUI then
    return
  end
  local c_UMG_Crosshair = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.CrosshairUI)
  if c_UMG_Crosshair then
    c_UMG_Crosshair:ShowCrosshair(bHas, bSame)
  end
end

function s_CSM_SUIM_SkillUI_Base:UpdateCrosshairInfoByTick(CharacterInfo)
  if not self.UMG_NameType.CrosshairUI then
    return
  end
  local c_UMG_Crosshair = self.ParentSubModule:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.CrosshairUI)
  if c_UMG_Crosshair then
    c_UMG_Crosshair:UpdateCrosshairInfoByTick(CharacterInfo)
  end
end

function s_CSM_SUIM_SkillUI_Base:BuildUMGNameType()
  self.UMG_NameType = {}
  for typeKey, semantic in pairs(WIDGET_TYPE_TO_SEMANTIC) do
    if self.WidgetList and self.WidgetList[typeKey] then
      self.UMG_NameType[semantic] = self.WidgetList[typeKey].WidgetName
      _SP.Logger.Log("BuildUMGNameType: %s -> %s", semantic, self.WidgetList[typeKey].WidgetName)
    end
  end
end

function s_CSM_SUIM_SkillUI_Base:OnLoadSkillsWidget()
  if not self.WidgetList or not next(self.WidgetList) then
    return
  end
  self:BuildUMGNameType()
  for k, v in pairs(self.WidgetList) do
    local tag = v.WidgetName
    if not self.LoadHandles[tag] then
      local handle = _SP.UIManager:RequestUILoadHandle({v}, self.ParentSubModule, tag)
      handle:BindWidgetCreatedEvent(self, self.OnWidgetCreated, tag)
      handle:LoadWidget()
      handle:CreateWidget()
      self.LoadHandles[tag] = handle
    end
  end
end

function s_CSM_SUIM_SkillUI_Base:OnDestroySKillsWidget()
  if not self.WidgetList then
    return
  end
  for k, v in pairs(self.WidgetList) do
    local tag = v.WidgetName
    if self.LoadHandles[tag] then
      self.LoadHandles[tag]:ReleaseAll()
      self.LoadHandles[tag] = nil
    end
    self.ControllerList[tag] = nil
  end
end

function s_CSM_SUIM_SkillUI_Base:OnWidgetCreated(ControllerIDList, Tag)
  self.ControllerList[Tag] = self.ParentSubModule:GetViewModel():GetWidgetLuaObjectByID(ControllerIDList[1])
  if string.find(Tag, "UMG_SkillP") then
    self:InitSkillStatusBar(Tag)
  end
  if string.find(Tag, "UMG_UltimateCustom") then
    self:InitUltimateCustom(Tag)
  end
  if string.find(Tag, "UMG_SkillCues") then
    self:InitSkillCues(Tag)
  end
  if self.IsOpen and self:CheckWidgetLoaded() then
    self:OpenAllUI()
  end
end

function s_CSM_SUIM_SkillUI_Base:InitSkillStatusBar()
  local vm = self.ParentSubModule:GetViewModel()
  if not vm then
    return
  end
  local barInfo = self.WidgetList and self.WidgetList.UMG_SkillBar
  if not barInfo then
    return
  end
  local BarWidgetName = barInfo.WidgetName
  local CommonUISM = self.ParentSubModule:GetOtherSubModule("CommonUISubModule")
  if not CommonUISM then
    return
  end
  local StatusBar = CommonUISM:GetViewModel():GetWidgetLuaObject("UMG_StatusBar")
  local Widget = vm:GetWidgetBlueprintObject(BarWidgetName)
  if Widget then
    StatusBar:AddBarWidget(Widget)
    vm:CloseWidget(BarWidgetName)
  else
    _SP.Logger.LogWarn("s_CSM_SUIM_SkillUI_Base:InitSkillStatusBar Widget is nil, BarWidgetName: %s", BarWidgetName)
  end
end

function s_CSM_SUIM_SkillUI_Base:InitUltimateCustom()
  local vm = self.ParentSubModule:GetViewModel()
  if not vm then
    return
  end
  local barInfo = self.WidgetList and self.WidgetList.UMG_UltimateCustom
  if not barInfo then
    return
  end
  local BarWidgetName = barInfo.WidgetName
  local SkillButtonSM = self.ParentSubModule:GetOtherSubModule("UISkillButton")
  if not SkillButtonSM then
    return
  end
  local SkillCharacter = SkillButtonSM:GetViewModel():GetWidgetLuaObject("UMG_SkillCharacter")
  local Widget = vm:GetWidgetBlueprintObject(BarWidgetName)
  if Widget then
    SkillCharacter:AddBarWidget(Widget)
    vm:CloseWidget(BarWidgetName)
  else
    _SP.Logger.LogWarn("s_CSM_SUIM_SkillUI_Base:InitUltimateCustom Widget is nil, BarWidgetName: %s", BarWidgetName)
  end
end

function s_CSM_SUIM_SkillUI_Base:InitSkillCues()
  local vm = self.ParentSubModule:GetViewModel()
  if not vm then
    return
  end
  local barInfo = self.WidgetList and self.WidgetList.UMG_SkillCues
  if not barInfo then
    return
  end
  local BarWidgetName = barInfo.WidgetName
  local CommonUISM = self.ParentSubModule:GetOtherSubModule("CommonUISubModule")
  if not CommonUISM then
    return
  end
  local MainHeadList = CommonUISM:GetViewModel():GetWidgetLuaObject("UMG_MainHeadList")
  local Widget = vm:GetWidgetBlueprintObject(BarWidgetName)
  if Widget then
    self:MountSkillCues(MainHeadList, Widget, BarWidgetName)
    self:SetBackstageUIOpen(self:IsInShowWorldState())
  else
    _SP.Logger.LogWarn("s_CSM_SUIM_SkillUI_Base:InitSkillCues Widget is nil, BarWidgetName: %s", BarWidgetName)
  end
end

function s_CSM_SUIM_SkillUI_Base:MountSkillCues(MainHeadList, Widget, BarWidgetName)
  if not MainHeadList then
    _SP.Logger.LogWarn("s_CSM_SUIM_SkillUI_Base:MountSkillCues MainHeadList is nil, BarWidgetName: %s", BarWidgetName)
    return
  end
  local TeamIndex = self:GetTeamIndex()
  if not TeamIndex then
    _SP.Logger.LogWarn("s_CSM_SUIM_SkillUI_Base:MountSkillCues TeamIndex not found, BarWidgetName: %s", BarWidgetName)
    return
  end
  MainHeadList:AddBarWidget(Widget, TeamIndex)
  self.BackstageTeamIndex = TeamIndex
end

function s_CSM_SUIM_SkillUI_Base:RefreshBackstageMount()
  local BarWidgetName = self.UMG_NameType.SkillCues
  if not BarWidgetName or not self.ControllerList[BarWidgetName] then
    return
  end
  if self:GetTeamIndex() == self.BackstageTeamIndex then
    return
  end
  self:InitSkillCues()
end

function s_CSM_SUIM_SkillUI_Base:CheckWidgetLoaded()
  if not self.WidgetList or not next(self.WidgetList) then
    return false
  end
  for k, v in pairs(self.WidgetList) do
    _SP.Logger.Log("SM_Common_SkillsUIBase : CheckWidgetLoaded Tag=%s  ", v.WidgetName)
    if not self.ControllerList[v.WidgetName] then
      return false
    end
  end
  return true
end

function s_CSM_SUIM_SkillUI_Base:GetTableReader()
  return self:GetSubModuleOtherSystem("SkillUITableReader")
end

function s_CSM_SUIM_SkillUI_Base:GetTeamIndex()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  local TeamList = PlayerDetailDataModule and PlayerDetailDataModule:GetCurrentTeamList()
  if TeamList then
    local tableReader = self:GetTableReader()
    local DefaultSystemName = tableReader:GetDefaultSystemName()
    for Index, InstID in pairs(TeamList) do
      if InstID and InstID > 0 then
        local CharacterData = PlayerDetailDataModule:GetCharacterData(InstID)
        if CharacterData then
          local SystemName = tableReader:GetSystemNameByCharID(CharacterData.character_id) or DefaultSystemName
          if SystemName == self.SubSystemName then
            return Index
          end
        end
      end
    end
  end
  _SP.Logger.LogWarn("s_CSM_SUIM_SkillUI_Base:GetTeamIndex not found, SystemName: %s", tostring(self.SubSystemName))
  return nil
end

function s_CSM_SUIM_SkillUI_Base:BuildWeaponIdInfo()
  local configTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkillUIConfigTable)
  local weaponTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkillUIWeaponConfig)
  if not configTable or not weaponTable then
    return {}
  end
  local weaponIDListStr
  for _, row in pairs(configTable) do
    if row.SystemName == self.SystemName then
      weaponIDListStr = row.WeaponID_List
      break
    end
  end
  if not weaponIDListStr or "" == weaponIDListStr then
    return {}
  end
  local weaponIDs = {}
  for idStr in string.gmatch(weaponIDListStr, "[^#]+") do
    local id = tonumber(idStr)
    if id then
      weaponIDs[id] = true
    end
  end
  local result = {}
  for _, row in pairs(weaponTable) do
    if weaponIDs[row.ID] then
      result[row.SlotName] = {
        WeaponIndex = row.WeaponIndex,
        DepotID = row.DepotID
      }
    end
  end
  return result
end

function s_CSM_SUIM_SkillUI_Base:GetOtherSubModule(name)
  return self.ParentSubModule:GetOtherSubModule(name)
end

function s_CSM_SUIM_SkillUI_Base:GetCurrentCharacterInstID(character_id)
  local PlayerDetailDataModule = self.PlayerDetailDataModule or self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule or not character_id then
    return 0
  end
  local TeamInstIDs = PlayerDetailDataModule:GetCurrentTeamCharacterInstIDsConst()
  if TeamInstIDs then
    for _, InstID in pairs(TeamInstIDs) do
      if InstID and 0 ~= InstID then
        local CharacterData = PlayerDetailDataModule:GetCharacterData(InstID)
        if CharacterData and CharacterData.character_id == character_id then
          return InstID
        end
      end
    end
  end
  local TrialInstID = PlayerDetailDataModule:GetInstIDByCharacterID(character_id, PlayerDetailDataModule.CharacterDataSource.Trial, true)
  if TrialInstID and 0 ~= TrialInstID then
    return TrialInstID
  end
  return PlayerDetailDataModule:GetInstIDByCharacterID(character_id, PlayerDetailDataModule.CharacterDataSource.Server, true) or 0
end

function s_CSM_SUIM_SkillUI_Base:GetCharacterPawnID(character_id)
  if not character_id then
    return 0
  end
  local CharacterPawnIDRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterPawnIDTable, character_id)
  return CharacterPawnIDRow and CharacterPawnIDRow.PawnID or character_id
end

return s_CSM_SUIM_SkillUI_Base
