local c_UMG_VehicleOverviewUI_Panel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_VehicleOverviewUI_Panel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TalentInfo_Text_TalentInfo_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TalentInfo_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TalentInfo_Text_Value_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Detail_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.AttributeDataList = {}
  self.DataSystem = self:GetSubModuleSystem("DataSystem")
  self.VehicleModule = self:GetOtherSubModule("Vehicle")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.AttrList = self.WidgetBP and self.WidgetBP.AttrList
  self:SetWidgetLuaBindingLocalizedText("TalentInfo_Text_TalentInfo_Text", 1671000121)
  self:SetWidgetLuaBindingLocalizedText("Btn_Detail_InputPrompt_Txt_Key_Text", 1000001009)
end

function c_UMG_VehicleOverviewUI_Panel:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.AttributeDataList = {}
  self.VehicleModule = nil
end

function c_UMG_VehicleOverviewUI_Panel:OnShow()
  local MainFrameModule = self.ParentSubModule:GetMainFrameModule()
  if nil ~= MainFrameModule then
    MainFrameModule:RegisterMainFrameContent(self)
    MainFrameModule:ChangeSkillBG(true)
  end
  self:RefreshAttributeList()
  self:SetHorseShow()
  self:_UpdateSummary()
  self:_TrackAttrEnter()
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_VehicleOverviewUI_Panel:OnHidden()
  self:_TrackAttrLeave()
end

function c_UMG_VehicleOverviewUI_Panel:Common_Out_OnAnimationEnd()
  local MainFrameModule = self.ParentSubModule:GetMainFrameModule()
  if nil ~= MainFrameModule then
    MainFrameModule:UnRegisterMainFrameContent(self)
  end
  c_UMG_VehicleOverviewUI_Panel.Super.Common_Out_OnAnimationEnd(self)
end

function c_UMG_VehicleOverviewUI_Panel:_GetTrackVehicleParams()
  local Snapshot = self.VehicleModule and self.VehicleModule:GetVehicleDataSnapshot()
  local Equipped = Snapshot and Snapshot.equipped
  if nil == Equipped then
    return nil
  end
  return {
    mount_id = Equipped.id,
    mount_uid = Equipped.uid,
    is_owned = nil ~= Equipped.uid and self.VehicleModule.SubModuleConfig.MountTrackConfig.Owned.Owned or self.VehicleModule.SubModuleConfig.MountTrackConfig.Owned.Unowned
  }
end

function c_UMG_VehicleOverviewUI_Panel:_TrackAttrEnter()
  local Params = self:_GetTrackVehicleParams()
  if Params then
    self.VehicleModule:TrackDataReport_Mount_AttrEnter(Params)
  end
end

function c_UMG_VehicleOverviewUI_Panel:_TrackAttrLeave()
  local Params = self:_GetTrackVehicleParams()
  if Params then
    self.VehicleModule:TrackDataReport_Mount_AttrLeave(Params)
  end
end

function c_UMG_VehicleOverviewUI_Panel:SetHorseShow()
  local VehicleModule = self.VehicleModule
  if not VehicleModule then
    return
  end
  local Equipped = VehicleModule:GetEquippedVehicle()
  if nil == Equipped then
    _SP.Logger.LogWarn("c_UMG_VehicleOverviewUI_Panel:SetHorseShow: EquippedID is nil")
    return
  end
  self.VehicleModule:SetHorseShow(Equipped.id)
end

function c_UMG_VehicleOverviewUI_Panel:_UpdateSummary()
  local Activated, Total = 0, 0
  if self.DataSystem and type(self.DataSystem.GetTalentNodeCount) == "function" then
    Activated, Total = self.DataSystem:GetTalentNodeCount()
  end
  self:SetWidgetLuaBindingValue("TalentInfo_Text_Num_Text", tostring(Activated))
  self:SetWidgetLuaBindingValue("TalentInfo_Text_Value_Text", tostring(Total))
end

function c_UMG_VehicleOverviewUI_Panel:RefreshAttributeList()
  if not self.DataSystem then
    _SP.Logger.LogWarn("c_UMG_VehicleOverviewUI_Panel:RefreshAttributeList DataSystem is nil")
    return
  end
  self.AttributeDataList = self.DataSystem:GetHomeAttributeList() or {}
  if self.AttrList then
    self.AttrList:ClearItems()
    self.AttrList:BP_SetListItems(#self.AttributeDataList)
  end
end

function c_UMG_VehicleOverviewUI_Panel:BindEvent_AttrList_BP_OnEntryInitialized(Index, Widget)
  if not Widget then
    return
  end
  local Data = self.AttributeDataList[Index + 1]
  if not Data then
    return
  end
  Widget.Text_Attribute:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Data.AttributeName))
  Widget.Text_AttributeValue:SetText(Data.AttributeValue)
  if self.IconLoader and Data.AttributeIcon then
    self.IconLoader:LoadIcon(Data.AttributeIcon, self, self.OnAttributeIconLoaded, Widget.Image_AttributeIcon)
  end
end

function c_UMG_VehicleOverviewUI_Panel:OnAttributeIconLoaded(Texture, Widget)
  if Texture and Widget then
    Widget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_VehicleOverviewUI_Panel:BindEvent_Btn_Detail_Btn_AttrDetails_OnClicked()
  local Params = self:_GetTrackVehicleParams()
  if Params then
    local AttributeValues = {}
    for _, Data in ipairs(self.DataSystem and self.DataSystem:GetDetailAttributeList() or {}) do
      AttributeValues[#AttributeValues + 1] = tostring(Data.AttributeValue or "")
    end
    Params.mount_info = table.concat(AttributeValues, "_")
    Params.button_name = self.VehicleModule.SubModuleConfig.MountTrackConfig.AttrButton.ViewAll
    self.VehicleModule:TrackDataReport_Mount_Attr(Params)
  end
  if self.ViewModel then
    self.ViewModel:OpenWidget("UMG_VehicleOverviewUI_Attribute_Popup")
  end
end

return c_UMG_VehicleOverviewUI_Panel
