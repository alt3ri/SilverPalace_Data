local c_UMG_AccessPath_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AccessPath_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.AccessPathModule = self:GetOtherSubModule("AccessPathModule")
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1010210000)
  self.BindItemBtnIDList = {}
  self.BindUniFallView_ListInitID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_List.BP_OnEntryInitialized, self, self.UniFallView_List_BP_OnEntryInitialized)
  self.BindUniFallView_ListReleaseID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_List.BP_OnEntryReleased, self, self.UniFallView_List_BP_OnEntryReleased)
end

function c_UMG_AccessPath_Popup:OnUnInitialize()
  if self.BindUniFallView_ListInitID ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindUniFallView_ListInitID)
    self.BindUniFallView_ListInitID = nil
  end
  if nil ~= self.BindUniFallView_ListReleaseID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindUniFallView_ListReleaseID)
    self.BindUniFallView_ListReleaseID = nil
  end
  for i = 1, #self.BindItemBtnIDList do
    self:UnRegisterBtnBindEvent(i)
  end
end

function c_UMG_AccessPath_Popup:InitData(AccessPathDataList)
  self.AccessPathDataList = AccessPathDataList
end

function c_UMG_AccessPath_Popup:OnShow()
  if self.AccessPathDataList == nil then
    return
  end
  self.WidgetBP.UniFallView_List:BP_ResetItems(#self.AccessPathDataList)
end

function c_UMG_AccessPath_Popup:OnHidden()
end

function c_UMG_AccessPath_Popup:UniFallView_List_BP_OnEntryInitialized(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  self:UnRegisterBtnBindEvent(LuaIndex)
  local AccessPathData = self.AccessPathDataList[LuaIndex]
  if nil == AccessPathData then
    return
  end
  local IsLock = AccessPathData:HasUnlockCondition() and not AccessPathData:IsUnlockConditionReached()
  if IsLock then
    Widget.Normal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Unlocked:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Text_GetMethod_1:SetText(AccessPathData.Title)
    local IsShowJump = AccessPathData:HasJump() and AccessPathData:CanJump()
    if IsShowJump then
      Widget.Image_Arrow:SetVisibility(UE.ESlateVisibility.Visible)
      self.BindItemBtnIDList[LuaIndex] = {}
      self.BindItemBtnIDList[LuaIndex].Click = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnClicked, self, self.OnClickedEvent, LuaIndex)
    else
      Widget.Image_Arrow:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  else
    Widget.Text_Unlocked:SetText(AccessPathData.Title)
    Widget.Normal:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Unlocked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  Widget.Locked:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_AccessPath_Popup:UniFallView_List_BP_OnEntryReleased(DelegateID, Index, Widget)
  self:UnRegisterBtnBindEvent(Index + 1)
end

function c_UMG_AccessPath_Popup:UnRegisterBtnBindEvent(LuaIndex)
  if self.BindItemBtnIDList[LuaIndex] and self.BindItemBtnIDList[LuaIndex].Click then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindItemBtnIDList[LuaIndex].Click)
  end
end

function c_UMG_AccessPath_Popup:OnClickedEvent(DeleID, LuaIndex)
  local AccessPathData = self.AccessPathDataList[LuaIndex]
  if nil == AccessPathData then
    return
  end
  AccessPathData:ExecuteJump()
  self:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
end

function c_UMG_AccessPath_Popup:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self.ParentSubModule ~= nil then
    self.ParentSubModule:TryExitSystem()
  end
end

return c_UMG_AccessPath_Popup
