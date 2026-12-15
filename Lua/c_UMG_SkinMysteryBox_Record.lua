local c_UMG_SkinMysteryBox_Record = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SkinMysteryBox_Record:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Title_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.MysteryBoxUISystem = self.ParentSubModule:GetActivitySkinMysteryBoxUISystem()
  if not self.MysteryBoxUISystem then
    _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Record:OnInitialize() MysteryBoxUISystem is nil")
    return
  end
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  if not self.ItemTableReader then
    _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Record:OnInitialize() ItemTableReader is nil")
  end
  self:SetWidgetLuaBindingLocalizedText("Title_Text_Name_Text", 1040500084)
  self:SetWidgetLuaBindingLocalizedText("Title_Text_Num_Text", 1040500085)
  self:SetWidgetLuaBindingLocalizedText("Title_Text_Time_Text", 1040500101)
  self.DrawRecords = {}
  self.GrandPrizeBlindBoxDropID = 0
  self.GrandPrizeDisplayData = nil
  self.RecordInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnRecordEntryInitialized)
  self.RecordReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryReleased, self, self.OnRecordEntryReleased)
end

function c_UMG_SkinMysteryBox_Record:OnUnInitialize()
  if self.RecordInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RecordInitHandle)
    self.RecordInitHandle = nil
  end
  if self.RecordReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RecordReleaseHandle)
    self.RecordReleaseHandle = nil
  end
end

function c_UMG_SkinMysteryBox_Record:OnShow()
  self:UpdateRecordInfo()
end

function c_UMG_SkinMysteryBox_Record:OnHidden()
end

function c_UMG_SkinMysteryBox_Record:UpdateRecordInfo()
  self.DrawRecords = self.MysteryBoxUISystem:GetDrawRecords()
  local GrandPrize = self.MysteryBoxUISystem:GetGrandPrizeInfo()
  self.GrandPrizeBlindBoxDropID = GrandPrize and GrandPrize.BlindBoxDropID or 0
  self.GrandPrizeDisplayData = self:BuildGrandPrizeDisplayData(GrandPrize)
  self.WidgetBP.UniFallView:BP_SetListItems(#self.DrawRecords)
end

function c_UMG_SkinMysteryBox_Record:BuildGrandPrizeDisplayData(GrandPrize)
  if not GrandPrize then
    return nil
  end
  local DropID = GrandPrize.ItemID
  local GrandPrizeItemInfo = self.ItemTableReader and self.ItemTableReader:GetItemInfoById(GrandPrize.ItemID)
  if GrandPrizeItemInfo and GrandPrizeItemInfo.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddDrop and GrandPrizeItemInfo.Param and GrandPrizeItemInfo.Param[1] then
    DropID = GrandPrizeItemInfo.Param[1]
  end
  local DropRewardShow = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(DropID) or {}
  local FirstText = DropRewardShow[1]
  if not FirstText then
    return nil
  end
  local RewardParams = _SP.SPUtil.split(FirstText, "=")
  local ItemID = tonumber(RewardParams[1]) or 0
  local Rare = 0
  if self.ItemTableReader then
    local ItemInfo = self.ItemTableReader:GetItemInfoById(ItemID)
    Rare = ItemInfo and tonumber(ItemInfo.Rare) or 0
  end
  return {
    ItemID = ItemID,
    ItemCount = tonumber(RewardParams[2]) or 0,
    Rare = Rare
  }
end

function c_UMG_SkinMysteryBox_Record:OnRecordEntryInitialized(delegateID, Index, Widget)
  local RecordData = self.DrawRecords[Index + 1]
  if not RecordData then
    return
  end
  local ItemID = RecordData.ItemID
  local ItemCount = RecordData.ItemCount or 0
  local Rare = RecordData.Rare
  local bIsGrandPrize = self.GrandPrizeBlindBoxDropID > 0 and self.GrandPrizeBlindBoxDropID == RecordData.BlindBoxDropID
  if bIsGrandPrize then
    local DisplayData = self.GrandPrizeDisplayData
    if DisplayData then
      ItemID = DisplayData.ItemID
      ItemCount = DisplayData.ItemCount
      Rare = DisplayData.Rare
    end
  end
  local NameID = 0
  if self.ItemTableReader then
    local ItemInfo = self.ItemTableReader:GetItemInfoById(ItemID)
    if ItemInfo then
      NameID = tonumber(ItemInfo.Name) or 0
      Rare = not bIsGrandPrize and tonumber(ItemInfo.Rare) or Rare
    end
  end
  local NameText = _SP.MultiLanguageManager:GetLanguageTransData(NameID)
  if ItemCount > 1 then
    NameText = NameText .. "*" .. ItemCount
  end
  Widget.Text_Name:SetText(NameText)
  local TextColorList = Widget.TextColor:ToTable()
  Widget.Text_Name:SetColorAndOpacity(TextColorList[Rare])
  Widget.Text_Num:SetText(tostring(ItemCount))
  local TimeZoneOffset = _SP.GameTimeClockSystem:GetTimeZoneOffset() or 0
  Widget.Text_Time:SetText(_SP.GameTimeClockSystem:GetFormattedTimeData(RecordData.DrawTime + TimeZoneOffset))
end

function c_UMG_SkinMysteryBox_Record:OnRecordEntryReleased(delegateID, Index, Widget)
end

return c_UMG_SkinMysteryBox_Record
