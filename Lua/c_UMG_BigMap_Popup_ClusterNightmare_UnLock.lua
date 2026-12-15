local c_UMG_BigMap_Popup_ClusterNightmare_UnLock = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Comp_Base")

function c_UMG_BigMap_Popup_ClusterNightmare_UnLock:OnInitialize()
  self.TargetInfoList = {}
  self.BindId_UnLockEntryInit = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_UnLock.BP_OnEntryInitialized, self, self.OnUnLockEntryInitialized)
  self.WidgetBP.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1820100009))
end

function c_UMG_BigMap_Popup_ClusterNightmare_UnLock:OnUnInitialize()
  if self.BindId_UnLockEntryInit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindId_UnLockEntryInit)
    self.BindId_UnLockEntryInit = nil
  end
  self.TargetInfoList = {}
end

function c_UMG_BigMap_Popup_ClusterNightmare_UnLock:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
  self.TargetInfoList = {}
  if self.TagInfo then
    local TaskNavModule = self:GetOtherSubModule("TaskNavModule")
    if TaskNavModule then
      local TargetInfoList = TaskNavModule:GetTaskTargetInfoList(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest, self.TagInfo.TagID)
      if TargetInfoList then
        self.TargetInfoList = TargetInfoList
      end
    else
      _SP.Logger.LogWarn("c_UMG_BigMap_Popup_ClusterNightmare_UnLock:OnLoadData TaskNavModule is nil")
    end
  end
  self:RefreshView()
end

function c_UMG_BigMap_Popup_ClusterNightmare_UnLock:OnShow()
  self:RefreshView()
end

function c_UMG_BigMap_Popup_ClusterNightmare_UnLock:OnHidden()
end

function c_UMG_BigMap_Popup_ClusterNightmare_UnLock:RefreshView()
  local bHasData = #self.TargetInfoList > 0
  local Visibility = bHasData and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBP:SetVisibility(Visibility)
  if self.ParentController then
    self.ParentController:SetWidgetLuaBindingValue("Overlay_MidInfo_1_Visibility", Visibility)
  end
  if bHasData then
    self.WidgetBP.UniFallView_UnLock:BP_SetListItems(#self.TargetInfoList)
  end
end

function c_UMG_BigMap_Popup_ClusterNightmare_UnLock:OnUnLockEntryInitialized(DelegateID, ItemIndex, ItemWidget)
  local TargetInfo = self.TargetInfoList[ItemIndex + 1]
  if not TargetInfo or not ItemWidget then
    return
  end
  ItemWidget.Txt_UnLock:SetText(_SP.LocalizeUtil.GetLocalizeText(TargetInfo.TransID))
  ItemWidget.Icon_Currency:SetVisibility(UE.ESlateVisibility.Collapsed)
  ItemWidget.Text_Currency:SetText(string.format("%d/%d", TargetInfo.CurProgress or 0, TargetInfo.MaxProgress or 0))
end

return c_UMG_BigMap_Popup_ClusterNightmare_UnLock
