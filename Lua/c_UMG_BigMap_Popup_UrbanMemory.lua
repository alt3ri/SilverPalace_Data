local c_UMG_BigMap_Popup_UrbanMemory = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Comp_Base")

function c_UMG_BigMap_Popup_UrbanMemory:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RichTxt_UnlockContent_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichTxt_UnlockTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_BigMap_Popup_UrbanMemory:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
  if not self.TagInfo then
    return
  end
  local NPCCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable, self.TagInfo.TagID)
  if not NPCCfg then
    _SP.Logger.LogCfgError("P_FunctionalNPCTable", self.TagInfo.TagID, nil, "c_UMG_BigMap_Popup_UrbanMemory:OnShow_SubClass Config error, NPCID: %d", self.TagInfo.TagID)
    return
  end
  local ObserveID = NPCCfg.TemplateID
  local UrbanMemoryModule = self:GetOtherSubModule("UrbanMemory")
  if not UrbanMemoryModule then
    _SP.Logger.LogWarn("c_UMG_BigMap_Popup_UrbanMemory:OnShow_SubClass:UrbanMemory is nil")
    return
  end
  local IconState = UrbanMemoryModule:GetObserveCollectionStateByID(NPCCfg.TemplateID)
  local IsUnLock = UrbanMemoryModule:GetUrbanMemoryTagIsLockState(IconState, NPCCfg.TemplateID)
  if not IsUnLock then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self:SetWidgetLuaBindingLocalizedText("RichTxt_UnlockTitle_Text", 1011703002)
  local C_ObserveboardTemplate = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ObserveboardTable)
  local UrbanMemoryInfo = C_ObserveboardTemplate[ObserveID]
  if not UrbanMemoryInfo then
    _SP.Logger.LogCfgError("C_ObserveboardTable", nil, nil, "c_UMG_BigMap_Side_UrbanMemory:UrbanMemoryInfo not found TagID: %d", ObserveID)
    return
  end
  if not UrbanMemoryInfo.UnlockedMapCondition then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_UrbanMemory:UnlockedMapCondition not found TagID: %d", ObserveID)
  end
  self:SetWidgetLuaBindingLocalizedText("RichTxt_UnlockContent_Text", UrbanMemoryInfo.UnlockedMapCondition)
end

function c_UMG_BigMap_Popup_UrbanMemory:OnUnInitialize()
end

function c_UMG_BigMap_Popup_UrbanMemory:OnShow()
end

function c_UMG_BigMap_Popup_UrbanMemory:OnHidden()
end

return c_UMG_BigMap_Popup_UrbanMemory
