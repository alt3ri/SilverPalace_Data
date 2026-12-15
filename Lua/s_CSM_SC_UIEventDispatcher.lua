local s_CSM_SC_UIEventDispatcher = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SC_UIEventDispatcher:OnConstruct(waitingList)
end

function s_CSM_SC_UIEventDispatcher:OnInitialize(waitingList)
  self.OnComposedSucceedHandle = self:GetSubModuleOtherSystem("SCData"):RegisterOnSCCombined(self, self.OnComposedSucceed)
  self.OnGetSilverCreatureHandle = self:GetSubModuleOtherSystem("SCData"):RegisterOnAcquireNewSC(self, self.OnGetSilverCreature)
  self.DataSys = self:GetSubModuleOtherSystem("SCData")
end

function s_CSM_SC_UIEventDispatcher:OnInitializeNetworkData(waitingList)
end

function s_CSM_SC_UIEventDispatcher:OnActive()
end

function s_CSM_SC_UIEventDispatcher:OnClear(waitingList)
end

function s_CSM_SC_UIEventDispatcher:OnUnInitialize()
  if self.OnComposedSucceedHandle then
    self:GetSubModuleOtherSystem("SCData"):UnRegisterOnSCCombined(self.OnComposedSucceedHandle)
  end
  if self.OnGetSilverCreatureHandle then
    self:GetSubModuleOtherSystem("SCData"):UnRegisterOnAcquireNewSC(self.OnGetSilverCreatureHandle)
  end
end

function s_CSM_SC_UIEventDispatcher:OpenSilverCreatureMainPanelWithParams(Param)
  _SP.SystemFunctionController:SwitchMutexGroup("SilverCreatureUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {CreatureID = Param}, false)
end

function s_CSM_SC_UIEventDispatcher:OnGetSilverCreature(CreatureID)
  local Status = self.DataSys:GetSCDataByBindID(CreatureID)
  local SilverCreatureList = {}
  local SilverCreatureInfo = {
    id = Status.item_id,
    Creature = CreatureID,
    num = 1,
    OldCreature = -1
  }
  table.insert(SilverCreatureList, SilverCreatureInfo)
  local ItemsidePanelModule = self:GetOtherSubModule("ItemsidePanel")
  ItemsidePanelModule:PushNewSideTip(SilverCreatureList)
end

function s_CSM_SC_UIEventDispatcher:OnComposedSucceed(NewCreatureID, OldCreatureData)
  local SilverCreatureUIModule = self:GetOtherSubModule("SilverCreatureUIModule")
  if SilverCreatureUIModule then
    local PopupSubModule = self:GetOtherSubModule("Popup")
    if PopupSubModule then
      PopupSubModule:OpenComposeCreaturePopup(NewCreatureID, OldCreatureData)
    end
  else
    local Status = self.DataSys:GetSCDataByBindID(NewCreatureID)
    local SilverCreatureList = {}
    local SilverCreatureInfo = {
      id = Status.item_id,
      Creature = NewCreatureID,
      num = 1,
      OldCreature = OldCreatureData
    }
    table.insert(SilverCreatureList, SilverCreatureInfo)
    local ItemsidePanelModule = self:GetOtherSubModule("ItemsidePanel")
    ItemsidePanelModule:PushNewSideTip(SilverCreatureList)
  end
end

return s_CSM_SC_UIEventDispatcher
