local c_UMG_AniPop_SkillDesc = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local IconWidgetList = {
  {
    WidgetName = "UMG_GuideTips_Slot",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideTips/UMG_GuideTips_Slot.UMG_GuideTips_Slot_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GuideTips/Controller/c_UMG_GuideTips_Slot"
  }
}
local VideoWidgetList = {
  {
    WidgetName = "UMG_GuideTips_Movie_Slot",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideTips/UMG_GuideTips_Movie_Slot.UMG_GuideTips_Movie_Slot_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GuideTips/Controller/c_UMG_GuideTips_Movie_Slot"
  }
}

function c_UMG_AniPop_SkillDesc:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.GuidePageData = nil
  self.SlotLoadHandleMap = {}
  self.GuideSlotControllerIDMap = {}
  self.Handle_BottomSkillListChild = {}
  self.PageIndex = 0
end

function c_UMG_AniPop_SkillDesc:OnUnInitialize()
  self:DestroyPageWidget()
end

function c_UMG_AniPop_SkillDesc:OnShow()
  self:DestroyPageWidget()
  self.WidgetBinding.Btn_Left_bDisable = true
  self.WidgetBinding.Btn_Right_bDisable = true
  self.OnPageChangedHandle = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.WidgetBP.PageView_GuideList.BP_OnPageChanged, self, self.OnPageChangedCallBack)
  self.Handle_SkillList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Skill.BP_OnEntryInitialized, self, self.RefreshBottomSkillList)
  self.Handle_SkillListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Skill.BP_OnEntryReleased, self, self.ReleaseBottomSkillsList)
end

function c_UMG_AniPop_SkillDesc:OnHidden()
  if self.OnPageChangedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnPageChangedHandle)
    self.OnPageChangedHandle = nil
  end
  if self.Handle_SkillList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_SkillList)
    self.Handle_SkillList = nil
  end
  if self.Handle_SkillListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_SkillListReleased)
    self.Handle_SkillListReleased = nil
  end
end

function c_UMG_AniPop_SkillDesc:SetPinContent()
  self.WidgetBP.Btn_Left.Key_Console:WBPSetText("<img id=\"Gamepad_LeftShoulder\"/>")
  self.WidgetBP.Btn_Right.Key_Console:WBPSetText("<img id=\"Gamepad_RightShoulder\"/>")
end

function c_UMG_AniPop_SkillDesc:SetData(SkillData)
  if not SkillData then
    _SP.Logger.LogWarn("c_UMG_AniPop_SkillDesc:SetData is nil")
    return
  end
  self.GuidePageData = SkillData
  self.PageIndex = 0
end

function c_UMG_AniPop_SkillDesc:RefreshBottomSkills(SkillData)
  local SkillDataCount = _SP.SPUtil.CountTableNum(SkillData)
  self.WidgetBP.UniFallView_Skill:BP_SetListItems(SkillDataCount)
end

function c_UMG_AniPop_SkillDesc:RefreshPageButtonState(NewPageIndex)
  local ToTalPageNum = #self.GuidePageData
  if ToTalPageNum > 1 then
    self.WidgetBinding.Btn_Left_bDisable = 1 == NewPageIndex
    self.WidgetBinding.Btn_Right_bDisable = NewPageIndex == ToTalPageNum
  else
    self.WidgetBinding.Btn_Left_bDisable = true
    self.WidgetBinding.Btn_Right_bDisable = true
  end
end

function c_UMG_AniPop_SkillDesc:UpdateGuidePageUIInfo(NewPageIndex)
  local CurrentPageData = self.GuidePageData[NewPageIndex]
  if not CurrentPageData then
    _SP.Logger.LogWarn("c_UMG_AniPop_SkillDesc:UpdateGuidePageUIInfo() CurrentPageData is nil, Index : " .. NewPageIndex)
    return
  end
  self:RefreshPageButtonState(NewPageIndex)
  local GuideTitle = CurrentPageData.GuideTitle or 0
  self:SetWidgetLuaBindingValue("Text_Title_Text", GuideTitle)
  local GuideContent = CurrentPageData.GuideContent or 0
  self:SetWidgetLuaBindingValue("Text_Content_Text", GuideContent)
  for k, v in pairs(self.GuideSlotControllerIDMap) do
    local LuaController = self.ViewModel:GetWidgetLuaObjectByID(v)
    if LuaController then
      LuaController:UpdateMedia(NewPageIndex)
    end
  end
end

function c_UMG_AniPop_SkillDesc:DestroyPageWidget()
  for Index, ControllerID in pairs(self.GuideSlotControllerIDMap) do
    self.ViewModel:CloseWidgetByID(ControllerID)
  end
  self.GuideSlotControllerIDMap = {}
  for Index, LoadHandle in pairs(self.SlotLoadHandleMap) do
    LoadHandle:ReleaseAll()
  end
  self.SlotLoadHandleMap = {}
end

function c_UMG_AniPop_SkillDesc:LoadGuidePageView()
  local CurrentPageData = self.GuidePageData[1]
  if not CurrentPageData then
    _SP.Logger.LogWarn("c_UMG_AniPop_SkillDesc:LoadGuidePageView() CurrentPageData is nil, Index : " .. 1)
    return
  end
  for Index, CurrentPageData in ipairs(self.GuidePageData) do
    if CurrentPageData.GuideIcon then
      self:CreateSingleGuideSlot(Index, IconWidgetList)
    elseif CurrentPageData.GuideVideo then
      self:CreateSingleGuideSlot(Index, VideoWidgetList)
    end
  end
end

function c_UMG_AniPop_SkillDesc:CreateSingleGuideSlot(Index, WidgetList)
  local WidgetName = WidgetList[1].WidgetName .. Index
  local LoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetList, self.ParentSubModule, WidgetName)
  if not LoadHandle then
    _SP.Logger.LogFormat("[Guide] c_UMG_AniPop_SkillDesc Failed to request LoadHandle for " .. WidgetName)
    return
  end
  self.SlotLoadHandleMap[Index] = LoadHandle
  LoadHandle:BindWidgetCreatedEvent(self, self.InitGuideSlotByConfig, Index)
  LoadHandle:LoadWidget()
  LoadHandle:CreateWidget()
end

function c_UMG_AniPop_SkillDesc:InitGuideSlotByConfig(ControllerIDList, Index)
  for k, ControllerID in pairs(ControllerIDList) do
    local Widget = self.ViewModel:GetWidgetBlueprintObjectByID(ControllerID)
    local LuaController = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
    if Widget and LuaController then
      self.WidgetBP.PageView_GuideList:InsertChildAt(Widget, Index)
      self.ViewModel:OpenWidgetByID(ControllerID)
      LuaController:UpdateGuideInfo(Index, self.GuidePageData[Index])
      self.GuideSlotControllerIDMap[#self.GuideSlotControllerIDMap + 1] = ControllerID
      if #self.GuideSlotControllerIDMap == #self.GuidePageData then
        self.PageIndex = (self.WidgetBP.PageView_GuideList:GetCurrentPage() or 0) + 1
        self:UpdateGuidePageUIInfo(self.PageIndex)
      end
    end
  end
end

function c_UMG_AniPop_SkillDesc:RefreshSkill()
end

function c_UMG_AniPop_SkillDesc:RefreshBottomSkillList(delegateID, itemIndex, ItemListChild)
  self.Handle_BottomSkillListChild[itemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnClicked, self, self.OnClicked_BottomSkillListChild, itemIndex)
end

function c_UMG_AniPop_SkillDesc:ReleaseBottomSkillsList(delegateID, itemIndex, ItemListChild)
  if self.Handle_BottomSkillListChild[itemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_BottomSkillListChild[itemIndex])
    self.Handle_BottomSkillListChild[itemIndex] = nil
  end
end

function c_UMG_AniPop_SkillDesc:OnClicked_BottomSkillListChild(ObjectID, IndexNum)
  local NewPageIndex = IndexNum + 1
  local TotalCount = self.GuidePageData and #self.GuidePageData or 0
  if NewPageIndex < 1 or NewPageIndex > TotalCount then
    _SP.Logger.LogWarn("c_UMG_AniPop_SkillDesc:OnClicked_BottomSkillListChild invalid index = " .. tostring(NewPageIndex))
    return
  end
  local OldIndex = self.PageIndex
  if OldIndex == NewPageIndex then
    return
  end
  self.PageIndex = NewPageIndex
  self.WidgetBP.PageView_GuideList:TurnToPage(NewPageIndex - 1)
  self:_UpdateSkillSelectAnim(OldIndex, NewPageIndex)
end

function c_UMG_AniPop_SkillDesc:_UpdateSkillSelectAnim(OldIndex, NewIndex)
  local SkillFallView = self.WidgetBP and self.WidgetBP.UniFallView_Skill
  if not SkillFallView then
    return
  end
  local LastSkillWidget
  if OldIndex >= 1 then
    LastSkillWidget = SkillFallView:GetEntryWidgetFromItem(OldIndex - 1)
  end
  local CurrentSkillWidget = SkillFallView:GetEntryWidgetFromItem(NewIndex - 1)
  if LastSkillWidget then
  end
  if CurrentSkillWidget then
  end
end

function c_UMG_AniPop_SkillDesc:OnPageChangedCallBack(_, WidgetIndex)
  if nil == WidgetIndex then
    return
  end
  local NewPageIndex = WidgetIndex + 1
  if NewPageIndex == self.PageIndex then
    return
  end
  self.PageIndex = NewPageIndex
  self.bPageTurning = false
  self:UpdateGuidePageUIInfo(NewPageIndex)
end

function c_UMG_AniPop_SkillDesc:Button_Left_OnButtonClicked()
  if self.WidgetBinding.Btn_Left_bDisable or self.bPageTurning then
    return
  end
  self.bPageTurning = true
  local OldSkillIndex = self.PageIndex - 1
  local NewSkillIndex = self.PageIndex - 2
  self.WidgetBP.PageView_GuideList:TurnToPage(NewSkillIndex)
  self:_UpdateSkillSelectAnim(OldSkillIndex + 1, NewSkillIndex + 1)
end

function c_UMG_AniPop_SkillDesc:Button_Right_OnButtonClicked()
  if self.WidgetBinding.Btn_Right_bDisable or self.bPageTurning then
    return
  end
  self.bPageTurning = true
  local OldSkillIndex = self.PageIndex - 1
  local NewSkillIndex = self.PageIndex
  self.WidgetBP.PageView_GuideList:TurnToPage(NewSkillIndex)
  self:_UpdateSkillSelectAnim(OldSkillIndex + 1, NewSkillIndex + 1)
end

return c_UMG_AniPop_SkillDesc
