local s_CSM_H_HomesteadFurnitureUsage = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_H_HomesteadFurnitureUsage:OnConstruct(waitingList)
  self.CurrentHomeDecorationActionGScenarioData = nil
  self.HomesteadGuestSystem = self:GetSubModuleOtherSystem("HomesteadGuest")
end

function s_CSM_H_HomesteadFurnitureUsage:OnInitialize(waitingList)
  local HomeDecorationSubModule = self:GetOtherSubModule("HomeDecoration")
  if HomeDecorationSubModule then
    self.HomeDecorationActionDispatcher = self.ParentSubModule.MainModule.EventDispatcher
    self.HomeDecorationActionEventID = self.HomeDecorationActionDispatcher:RegisterEvent(HomeDecorationSubModule.SubModuleConfig.InteractionActionEvent, self, self.OnHomeDecorationAction)
  end
end

function s_CSM_H_HomesteadFurnitureUsage:OnUnInitialize()
  if self.HomeDecorationActionEventID then
    self.HomeDecorationActionDispatcher:UnRegisterEvent(self.HomeDecorationActionEventID)
  end
end

function s_CSM_H_HomesteadFurnitureUsage:OnClear(waitingList)
end

function s_CSM_H_HomesteadFurnitureUsage:OnActive()
end

function s_CSM_H_HomesteadFurnitureUsage:_TrackFurnitureInteraction(DecorationItemID, FurnitureType, InteractType, CharacterInstID)
  self.ParentSubModule:TrackDataReport_HouseInterior_FurnitureInteract({
    furniture_id = DecorationItemID,
    furniture_type = FurnitureType,
    house_id = self.ParentSubModule:GetCurrentInteriorHouseID(),
    interact_type = InteractType,
    character_id = CharacterInstID
  })
end

function s_CSM_H_HomesteadFurnitureUsage:OnHomeDecorationAction(ActionType, SlotID, DecorationItemID, InteractionActionParam1)
  if ActionType == _SP.DataManager.DataEnumTypeConfig.HomeDecorationInteractionActionType.Action then
    self:_TrackFurnitureInteraction(DecorationItemID, 2, tonumber(InteractionActionParam1) or 0, nil)
  elseif ActionType == _SP.DataManager.DataEnumTypeConfig.HomeDecorationInteractionActionType.Scenario then
    self:_TrackFurnitureInteraction(DecorationItemID, 1, tonumber(InteractionActionParam1) or 0, nil)
    self.CurrentHomeDecorationActionGScenarioData = {
      ActionType = ActionType,
      SlotID = SlotID,
      DecorationItemID = DecorationItemID,
      InteractionActionParam1 = InteractionActionParam1
    }
    self.ParentSubModule:OpenHomeDecorationInteractionUI()
  elseif ActionType == _SP.DataManager.DataEnumTypeConfig.HomeDecorationInteractionActionType.ChangeItem then
    _SP.SystemFunctionController:SwitchGroupByUserOperation("HomesteadDecorationUI", {
      EntryMode = "FixedFurniture",
      PositionID = SlotID
    })
  elseif ActionType == _SP.DataManager.DataEnumTypeConfig.HomeDecorationInteractionActionType.ButlerSkillRewardUI then
    self.ParentSubModule:OpenButlerSkillRewardGainUI()
  end
end

function s_CSM_H_HomesteadFurnitureUsage:PlayGScenarioWithCurrentHomeDecorationActionSlotAndItemID(CharacterID)
  if self.CurrentHomeDecorationActionGScenarioData == nil or nil == CharacterID then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadFurnitureUsage:PlayGScenarioWithCurrentHomeDecorationActionSlotAndItemID nil")
    return
  end
  local DecorationItemID = self.CurrentHomeDecorationActionGScenarioData.DecorationItemID
  local SlotID = self.CurrentHomeDecorationActionGScenarioData.SlotID
  local PlayerDetailSubModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailSubModule then
    return
  end
  local CharacterInstID = PlayerDetailSubModule:GetInstIDByCharacterID(CharacterID, nil, true)
  local CharacterSkilID = PlayerDetailSubModule:GetCharacterCurrentSkinID(CharacterInstID)
  self.ParentSubModule:ReqCurrentHouseInteriorCharInteract(DecorationItemID, CharacterID)
  self:ParseConfigAndPlayGScenario(SlotID, DecorationItemID, CharacterSkilID)
end

function s_CSM_H_HomesteadFurnitureUsage:GetCurrentHomeDecorationActionItemAllowAndForbiddenCharacterIDList()
  if self.CurrentHomeDecorationActionGScenarioData == nil then
    return {}, {}
  end
  local DecorationItemID = self.CurrentHomeDecorationActionGScenarioData.DecorationItemID
  local P_HomeDecorationItemDataRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HomeDecorationItemTable, DecorationItemID)
  if nil == P_HomeDecorationItemDataRow then
    return {}, {}
  end
  local ID = P_HomeDecorationItemDataRow.SourceConfigID or 0
  local C_HomeDecorationSoftTableDataRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HomeDecorationSoftTable, ID)
  if nil == C_HomeDecorationSoftTableDataRow then
    return {}, {}
  end
  return C_HomeDecorationSoftTableDataRow.InteractionAllowCharacterIDs or {}, C_HomeDecorationSoftTableDataRow.InteractionForbiddenCharacterIDs or {}
end

function s_CSM_H_HomesteadFurnitureUsage:ParseConfigAndPlayGScenario(SlotID, DecorationItemID, CharacterSkinID)
  local P_HomeDecorationItemDataRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HomeDecorationItemTable, DecorationItemID)
  if nil == P_HomeDecorationItemDataRow then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadFurnitureUsage:ParseConfigAndPlayGScenario P_HomeDecorationItemTable nil for DecorationItemID:%d", DecorationItemID)
    return
  end
  local ID = P_HomeDecorationItemDataRow.SourceConfigID or 0
  local C_HomeDecorationSoftTableDataRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HomeDecorationSoftTable, ID)
  if nil == C_HomeDecorationSoftTableDataRow then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadFurnitureUsage:ParseConfigAndPlayGScenario C_HomeDecorationSoftTable nil for DecorationItemID:%d", DecorationItemID)
    return
  end
  local GScenarioID
  for _, SkinIDToGScenarioIDStr in ipairs(C_HomeDecorationSoftTableDataRow.InteractionActionParam1 or {}) do
    local SplitArray = _SP.SPUtil.split(SkinIDToGScenarioIDStr, "=")
    local ParamCharacterSkinID = tonumber(SplitArray[1])
    if CharacterSkinID == ParamCharacterSkinID then
      GScenarioID = tonumber(SplitArray[2])
      break
    end
  end
  local HomeDecorationModule = self.ParentSubModule:GetOtherSubModule("HomeDecoration")
  if nil == HomeDecorationModule then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadFurnitureUsage:PlayGScenario HomeDecoration nil for SlotID:%d", SlotID)
    return
  end
  if GScenarioID then
    local bHide = C_HomeDecorationSoftTableDataRow.InteractionActionParam2
    HomeDecorationModule:PlayGScenario(SlotID, DecorationItemID, GScenarioID, CharacterSkinID, bHide)
  else
    _SP.Logger.LogWarn("s_CSM_H_HomesteadFurnitureUsage:PlayGScenario GScenarioID nil for SlotID:%d, DecorationItemID:%d, CharacterSkinID:%d", SlotID, DecorationItemID, CharacterSkinID)
  end
end

return s_CSM_H_HomesteadFurnitureUsage
