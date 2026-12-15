local c_UMG_Activity_UpCharacterTrial_Details_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local DescEntryRuleType = {ChildTitle = 0, Line = 4}

function c_UMG_Activity_UpCharacterTrial_Details_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Light_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Light_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Dark_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeBox_BtnDark_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Ket_R_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeBox_BtnLight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vx_Img_Role_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    SPScaleDevicePanel_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPScaleDevicePanel_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.RolePortraitVisibility = self.WidgetBP.Vx_Img_Role:GetVisibility()
  self.WidgetBP.Vx_Img_Role:SetVisibility(UE.ESlateVisibility.Hidden)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Details_Popup:OnInitialize() PlayerDetailDataModule is nil")
    return
  end
  self.InGameCharacterTrialUISystem = self.ParentSubModule:GetSubModuleSystem("InGameCharacterTrialUI")
  if not self.InGameCharacterTrialUISystem then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Details_Popup:OnInitialize() InGameCharacterTrialUISystem is nil")
    return
  end
  self.CharacterTrialModule = self:GetOtherSubModule("CharacterTrailSystem")
  if not self.CharacterTrialModule then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Details_Popup:OnInitialize() CharacterTrialModule is nil")
    return
  end
  self.CharacterInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_CharacterInfo)
  if not self.CharacterInfoController then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Details_Popup:OnInitialize() CharacterInfoController is nil")
    return
  end
  if self.WidgetBP and self.WidgetBP.UniFallView then
    self.PaginationController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UniFallView)
  end
  if not self.PaginationController then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Details_Popup:OnInitialize() PaginationController is nil")
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.PortraitSlotBasePosition = {}
  self.CurrentCharacterID = nil
  self:ResetParam()
  self.OnDescEntryInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.CustomView_Desc.BP_OnEntryInitialized, self, self.OnDescEntryInitialized)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:SetWidgetLuaBindingLocalizedText("Btn_Dark_Text_Info_Text", 1030000411)
  self:SetWidgetLuaBindingLocalizedText("Btn_Light_Text_Info_Text", 1030000411)
  self:SetWidgetLuaBindingLocalizedText("Key_L_WBPText", 1000001005)
  self:SetWidgetLuaBindingLocalizedText("Ket_R_WBPText", 1000001006)
  self:SetWidgetLuaBindingLocalizedText("Btn_Light_Key_Console_WBPText", 1000001001)
  self.WidgetBP.Btn_Dark:WBPSetDisableNotHit(true)
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:OnUnInitialize()
  if self.OnDescEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnDescEntryInitHandle)
    self.OnDescEntryInitHandle = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.CurrentCharacterID = nil
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:OnShow()
  self.InputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  self.ViewPageStateCache = self.CharacterTrialModule:GetViewPageState()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
  self.IsAllPagesViewed = self.ViewPageStateCache
  self:UpdateUpCharacterTrialInfo()
  if self.CharacterInfoController then
    self.CharacterInfoController:PlayCharacterInfoInAnim("AbyssGift_In")
  end
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:OnHidden()
  self.CharacterTrialModule:SetViewPageState(self.IsAllPagesViewed)
  self:ResetParam()
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:ResetParam()
  self.PageIndex = 1
  self.ViewPageStateCache = false
  self.IsAllPagesViewed = false
  self.CharacterUIData = nil
  self.PageList = nil
  self.DescEntryDataList = nil
  self.CharacterID = nil
  self.InputDevice = nil
  self.CurrentPortraitOffset = nil
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:SetCharacterUIData(CharacterUIData)
  self.CharacterUIData = CharacterUIData
  self.PageList = CharacterUIData and CharacterUIData.PageList
  if not self.PageList then
    return
  end
  for _, PageData in pairs(self.PageList) do
    PageData.DescEntryList, PageData.DescEntryDataList = self:BuildDescEntryList(PageData.ContentInfo)
  end
  if self.PaginationController then
    self.PaginationController:InitPointWidget(#self.PageList, 1)
  end
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:BuildDescEntryList(ContentInfo)
  local CustomViewList = {}
  local EntryDataList = {}
  for i, ContentData in ipairs(ContentInfo or {}) do
    if ContentData.ChildTitle then
      CustomViewList[#CustomViewList + 1] = DescEntryRuleType.ChildTitle
      EntryDataList[#EntryDataList + 1] = {
        Type = DescEntryRuleType.ChildTitle,
        ContentData = ContentData
      }
    end
    for _, SectionData in ipairs(ContentData.Sections) do
      CustomViewList[#CustomViewList + 1] = SectionData.Type
      EntryDataList[#EntryDataList + 1] = {
        Type = SectionData.Type,
        SectionData = SectionData
      }
    end
    if i < #ContentInfo then
      CustomViewList[#CustomViewList + 1] = DescEntryRuleType.Line
      EntryDataList[#EntryDataList + 1] = {
        Type = DescEntryRuleType.Line
      }
    end
  end
  return CustomViewList, EntryDataList
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:UpdateUpCharacterTrialInfo()
  if not self.CharacterUIData or not self.PageList then
    return
  end
  self.CharacterID = self.CharacterUIData.CharacterID
  self.CharacterInfoController:DisPlayCharacter(self.CharacterID)
  self:UpdateRolePortrait()
  self.WidgetBP.UniFallView.UniFallView:BP_SetListItems(#self.PageList)
  self:UpdatePageInfo(1)
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:UpdateRolePortrait()
  self.CurrentPortraitOffset = self.CharacterUIData.PortraitOffset
  self.CurrentCharacterID = self.CharacterID
  self.WidgetBP.Vx_Img_Role:SetVisibility(UE.ESlateVisibility.Hidden)
  _SP.UIManager.UIIconManager:SetPortraitSlotPosition(self.PortraitSlotBasePosition, nil, self.WidgetBP.Vx_Img_Role, nil)
  _SP.UIManager.UIIconManager:LoadCharacterTrialImg(self.CharacterID, self, self.OnLoadCharacterTrialImg, self.CharacterID)
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:ApplyRolePortrait(Texture)
  if Texture then
    self:SetWidgetLuaBindingValue("Vx_Img_Role_SetBrushFromTexture", Texture)
  end
  _SP.UIManager.UIIconManager:SetPortraitSlotPosition(self.PortraitSlotBasePosition, nil, self.WidgetBP.Vx_Img_Role, self.CurrentPortraitOffset)
  self.WidgetBP.Vx_Img_Role:SetVisibility(self.RolePortraitVisibility)
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:OnLoadCharacterTrialImg(Texture, RequestCharacterID)
  if RequestCharacterID ~= self.CurrentCharacterID then
    return
  end
  if not Texture then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Details_Popup:OnLoadCharacterTrialImg() \231\171\139\231\187\152\229\138\160\232\189\189\229\164\177\232\180\165\239\188\140\230\129\162\229\164\141\229\143\175\232\167\129 CharacterID : %s", tostring(RequestCharacterID))
    self:ApplyRolePortrait(nil)
    return
  end
  self:ApplyRolePortrait(Texture)
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:UpdatePageInfo(NewPageIndex)
  local PageData = self.PageList[NewPageIndex]
  if not PageData then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Details_Popup:UpdatePageInfo() PageData is nil, PageIndex: " .. NewPageIndex)
    return
  end
  local TotalPageNum = #self.PageList
  if NewPageIndex == TotalPageNum then
    self.IsAllPagesViewed = true
  end
  if 1 == NewPageIndex then
    self.WidgetBinding.SPScaleDevicePanel_Left_Visibility = UE.ESlateVisibility.Collapsed
  else
    self.WidgetBinding.SPScaleDevicePanel_Left_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  if NewPageIndex == TotalPageNum then
    self.WidgetBinding.SPScaleDevicePanel_Right_Visibility = UE.ESlateVisibility.Collapsed
  else
    self.WidgetBinding.SPScaleDevicePanel_Right_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  if self.IsAllPagesViewed then
    self.WidgetBinding.SizeBox_BtnLight_Visibility = UE.ESlateVisibility.Visible
    self.WidgetBinding.SizeBox_BtnDark_Visibility = UE.ESlateVisibility.Collapsed
  else
    self.WidgetBinding.SizeBox_BtnLight_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.SizeBox_BtnDark_Visibility = UE.ESlateVisibility.Visible
  end
  if self.PageIndex ~= NewPageIndex then
    if self.PaginationController then
      self.PaginationController:SetNewIndex(NewPageIndex)
    end
    self.PageIndex = NewPageIndex
  end
  local PageTitle = PageData.PageTitle
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", PageTitle)
  self.DescEntryDataList = PageData.DescEntryDataList
  self.WidgetBP.CustomView_Desc:SetEntryList(PageData.DescEntryList)
  self:PlayAnimation("Switch_In")
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:OnDescEntryInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local EntryData = self.DescEntryDataList and self.DescEntryDataList[TableIndex]
  if not EntryData then
    return
  end
  local Type = EntryData.Type
  if Type == _SP.DataManager.DataEnumTypeConfig.CharacterTrailContentType.Text then
    self:SetTextWidget(EntryData.SectionData, Index, Widget)
  elseif Type == _SP.DataManager.DataEnumTypeConfig.CharacterTrailContentType.ImageText then
    self:SetImageTextWidget(EntryData.SectionData, Index, Widget)
  elseif Type == _SP.DataManager.DataEnumTypeConfig.CharacterTrailContentType.Skill then
    self:SetSkillWidget(EntryData.SectionData, Index, Widget)
  elseif Type == DescEntryRuleType.ChildTitle then
    self:SetChildTitleWidget(EntryData.ContentData, Widget)
  end
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:SetChildTitleWidget(ContentData, Widget)
  local ChildTitle = ContentData.ChildTitle
  if ChildTitle then
    Widget.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ChildTitle))
  end
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:GetContentParamData(ContentData)
  local ParamData = ContentData.Param_PC
  if 2 == self.InputDevice then
    ParamData = ContentData.Param_Gamepad
  else
  end
  return ParamData
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:SetTextWidget(ContentData, Index, Widget)
  local ParamData = self:GetContentParamData(ContentData)
  local Desc = ParamData and ParamData[1]
  if Desc then
    Widget.Text_Deailt:SetText(_SP.MultiLanguageManager:GetLanguageTransData(tonumber(Desc)))
  end
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:SetImageTextWidget(ContentData, Index, Widget)
  local ParamData = self:GetContentParamData(ContentData)
  local IconNameList = {}
  local Desc
  if ParamData then
    for i = 1, #ParamData, 2 do
      local DataType = ParamData[i]
      local DataValue = ParamData[i + 1]
      if "Icon" == DataType and DataValue then
        if #IconNameList < 2 then
          IconNameList[#IconNameList + 1] = DataValue
        end
      elseif "Text" == DataType and DataValue then
        Desc = tonumber(DataValue)
      end
    end
  end
  local FirstIconWidget = Widget.UMG_Activity_UpCharacterTrial_Weapon
  local ArrowWidget = Widget.Img_Arrow
  local SecondIconWidget = Widget.UMG_Activity_UpCharacterTrial_Weapon_1
  if #IconNameList >= 1 then
    FirstIconWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local IconPath = self.InGameCharacterTrialUISystem:BuildIconPath(IconNameList[1])
    if IconPath then
      self.IconLoader:LoadIcon(IconPath, self, self.OnLoadImageTextIcon, FirstIconWidget.Img_Icon)
    end
  else
    FirstIconWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if #IconNameList >= 2 then
    ArrowWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    SecondIconWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local IconPath = self.InGameCharacterTrialUISystem:BuildIconPath(IconNameList[2])
    if IconPath then
      self.IconLoader:LoadIcon(IconPath, self, self.OnLoadImageTextIcon, SecondIconWidget.Img_Icon)
    end
  else
    ArrowWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    SecondIconWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if Desc then
    Widget.Text_Deailt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Text_Deailt:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Desc))
  else
    Widget.Text_Deailt:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:OnLoadImageTextIcon(Texture, IconImageWidget)
  if Texture and IconImageWidget then
    IconImageWidget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:SetSkillWidget(ContentData, Index, Widget)
  local ParamData = self:GetContentParamData(ContentData)
  local SkillID = ParamData and tonumber(ParamData[1])
  if not SkillID then
    return
  end
  local TalentNodeID = self.PlayerDetailDataModule:GetTalentNodeIDBySkillIDFromTable(self.CharacterID, SkillID)
  if not TalentNodeID then
    return
  end
  local NodeName = self.PlayerDetailDataModule:GetTalentNodeNameFromTable(self.CharacterID, TalentNodeID)
  Widget.Text_Name:SetText(NodeName)
  local IconPath = self.PlayerDetailDataModule:GetTalentNodeIconPathFromTable(self.CharacterID, TalentNodeID)
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadSkillIcon, Widget.Img_Skill_Icon)
  local Desc = self.PlayerDetailDataModule:GetTalentNodeBriefDescFromTable(self.CharacterID, TalentNodeID)
  Widget.Text_Deailt:SetText(Desc)
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:OnLoadSkillIcon(Texture, IconImageWidget)
  if Texture and IconImageWidget then
    IconImageWidget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:OnInputDeviceChanged(InputDevice)
  self.InputDevice = InputDevice
  self:UpdatePageInfo(self.PageIndex)
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:BindEvent_Btn_Click_OnClicked()
  if not self.ViewPageStateCache then
    return
  end
  self.InGameCharacterTrialUISystem:TryExitSystem()
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:BindEvent_Btn_Light_ButtonClickedEvent()
  self.InGameCharacterTrialUISystem:TryExitSystem()
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:BindEvent_Btn_Close_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.InGameCharacterTrialUISystem:TryExitSystem()
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:BindEvent_Btn_Left_Btn_ClickArea_OnClicked()
  local NewPageIndex = math.max(1, self.PageIndex - 1)
  self:UpdatePageInfo(NewPageIndex)
end

function c_UMG_Activity_UpCharacterTrial_Details_Popup:BindEvent_Btn_Right_Btn_ClickArea_OnClicked()
  local NewPageIndex = math.min(#self.PageList, self.PageIndex + 1)
  self:UpdatePageInfo(NewPageIndex)
end

return c_UMG_Activity_UpCharacterTrial_Details_Popup
