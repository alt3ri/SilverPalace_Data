local c_UMG_CharacterShowPreview_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterShowPreview_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_Character_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ViewPortrait_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Preview_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Preview_Txt_Title_R_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ViewPortrait_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Preview_Key_L_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.PreviewSystem = self.ParentSubModule:GetSubModuleSystem("CharacterMotivePreviewSystem")
  if not self.PreviewSystem then
    _SP.Logger.LogWarn("c_UMG_CharacterShowPreview_Main : CharacterMotivePreviewSystem is nil")
  end
  self:SetWidgetLuaBindingLocalizedText("Btn_Preview_Txt_Title_Text", 1010900120)
  self:SetWidgetLuaBindingLocalizedText("Btn_Preview_Txt_Title_R_Text", 1010900121)
  self:SetWidgetLuaBindingLocalizedText("Btn_ViewPortrait_Text_Info_Text", 1010900122)
  self.WidgetBP.UMG_Common_Top_Character.SPInputDevicePanel:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.UMG_Common_Top_Character.InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.UMG_Common_Top_Character.Btn_View:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.UMG_Common_Tab_Character_Mobile.UMG_Common_Btn_CircleL:SetVisibility(UE.ESlateVisibility.Collapsed)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top_Character, 1)
  self.WidgetBP.CharMotive_Info.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.CharMotive_Info.CharShow_EquipState:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.UMG_Common_Top_Character.WBP_Common_Title:WBPSetTitleVisable(false)
  self.WidgetBP.UMG_Common_Top_Character.WBP_Common_Title:WBPSetText_System(_SP.MultiLanguageManager:GetLanguageTransData(1010900119))
  self.HeadIconList = self.WidgetBP.UMG_Common_Top_Character.UMG_Common_Character_Tab_PC.UniFallView_HeadList
  if self.HeadIconList ~= nil then
    self._head_icon_initialized_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.HeadIconList.BP_OnEntryInitialized, self, self._OnHeadIconInitialized)
    self._head_icon_released_delegate_id = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.HeadIconList.BP_OnEntryReleased, self, self._OnHeadIconReleased)
  else
    _SP.Logger.LogError("c_UMG_CharacterShow_Main:OnInitialize: Head icon list not found")
  end
  self.MotiveUniFallViewBindings = {}
end

function c_UMG_CharacterShowPreview_Main:OnUnInitialize()
  if self._head_icon_initialized_delegate_id ~= nil then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._head_icon_initialized_delegate_id)
    self._head_icon_initialized_delegate_id = nil
  end
  if nil ~= self._head_icon_released_delegate_id then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._head_icon_released_delegate_id)
    self._head_icon_released_delegate_id = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for k, v in pairs(self.MotiveUniFallViewBindings) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.MotiveUniFallViewBindings = {}
end

function c_UMG_CharacterShowPreview_Main:OnShow()
  self.LastOffsetOfEnd = nil
  self.PreviewItemIDList = self.PreviewSystem:GetPreviewItemList()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.WidgetBP.CharMotive_Info:PlayAnimation(self.WidgetBP.CharMotive_Info.Start_In)
  self.MotiveInfo = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.MotiveInfoClass).New(self.ParentSubModule, self.WidgetBP.CharMotive_Info)
  self.MotiveCard = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.MotiveCardClass).New(self.ParentSubModule, self.WidgetBP.CharMotive_Card)
  if nil ~= self.HeadIconList then
    local ItemCount = #self.PreviewItemIDList
    self.HeadIconList:BP_SetListItems(ItemCount)
  end
  self:UpdateContent()
  self:UpdateNavigationContext()
  self:ReportMotivePreview(1)
end

function c_UMG_CharacterShowPreview_Main:OnHidden()
  if self.MotiveInfo then
    self.MotiveInfo:OnDestroy()
    self.MotiveInfo = nil
  end
  if self.MotiveCard then
    self.MotiveCard:OnDestroy()
    self.MotiveCard = nil
  end
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_CharacterShowPreview_Main:OnCoreTick()
  local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 == CurInputDeviceType then
    local CurOffsetOfEnd = self.WidgetBP.CharMotive_Info.SPScrollBox:GetSPScrollOffsetOfEnd()
    if not self.LastOffsetOfEnd or 0 == self.LastOffsetOfEnd and CurOffsetOfEnd > 0 or self.LastOffsetOfEnd > 0 and 0 == CurOffsetOfEnd then
      self:UpdateNavigationContext()
    end
    self.LastOffsetOfEnd = CurOffsetOfEnd
  end
end

function c_UMG_CharacterShowPreview_Main:_OnHeadIconInitialized(delegate_id, index, Widget)
  index = index + 1
  local ItemID = self.PreviewItemIDList[index]
  _SP.UIManager:SetNavigationContextId(Widget, 2)
  if not ItemID then
    return
  end
  if not self.PreviewSystem then
    return
  end
  local MotivePath = self.PreviewSystem:GetMotiveIconPath(ItemID)
  Widget.Icon_Head:SetVisibility(UE.ESlateVisibility.Hidden)
  self.IconLoader:LoadIcon(MotivePath, self, self.OnLoadIconFinish, Widget.Icon_Head)
  local motive_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, ItemID)
  if motive_cfg then
    Widget:WBPSetState(motive_cfg.Rare)
  end
  if self.MotiveUniFallViewBindings and self.MotiveUniFallViewBindings[index] and self.MotiveUniFallViewBindings[index] > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MotiveUniFallViewBindings[index])
    self.MotiveUniFallViewBindings[index] = nil
  end
  self.MotiveUniFallViewBindings[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnClicked, self, self.OnClickedIcon, index)
  self:UpdateHeadWidgetSelectByID(Widget, self:GetCurSelectIndex() == index)
  Widget.Corner_Formation:SetVisibility(UE.ESlateVisibility.Hidden)
end

function c_UMG_CharacterShowPreview_Main:_OnHeadIconReleased(delegate_id, index, widget)
  index = index + 1
  if self.MotiveUniFallViewBindings and self.MotiveUniFallViewBindings[index] and self.MotiveUniFallViewBindings[index] > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MotiveUniFallViewBindings[index])
    self.MotiveUniFallViewBindings[index] = nil
  end
end

function c_UMG_CharacterShowPreview_Main:UpdateHeadWidgetSelectByID(Widget, bSelect)
  Widget:WBPSetSelect(bSelect)
end

function c_UMG_CharacterShowPreview_Main:OnLoadIconFinish(Texture, Widget)
  if not Texture then
    return
  end
  Widget:SetBrushFromTexture(Texture)
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_CharacterShowPreview_Main:OnClickedIcon(DelegateID, Index)
  local ItemID = self.PreviewItemIDList[Index]
  if not ItemID then
    return
  end
  if ItemID == self.PreviewSystem:GetCurPreviewID() then
    return
  end
  if not self.PreviewSystem then
    return
  end
  if self:GetCurSelectIndex() then
    local LastWidget = self.HeadIconList:GetEntryWidgetFromItem(self:GetCurSelectIndex() - 1)
    if LastWidget then
      self:UpdateHeadWidgetSelectByID(LastWidget, false)
    end
  end
  self.HeadIconList:BP_SetSelectedItem(Index - 1)
  self.PreviewSystem:SetCurPreviewID(ItemID)
  self.WidgetBP.CharMotive_Info:PlayAnimation(self.WidgetBP.CharMotive_Info.Switch_In)
  self:UpdateContent()
  local CurWidget = self.HeadIconList:GetEntryWidgetFromItem(Index - 1)
  if CurWidget then
    self:UpdateHeadWidgetSelectByID(CurWidget, true)
  end
  self:ReportMotivePreview(1)
end

function c_UMG_CharacterShowPreview_Main:UpdateContent()
  if not self.PreviewSystem then
    return
  end
  local motiveTableID = self.PreviewSystem:GetCurPreviewID()
  if not motiveTableID or motiveTableID <= 0 then
    return
  end
  local Level, Refine
  if self.PreviewSystem:GetIsPreviewMaxLevel() then
    Level = self.PreviewSystem:GetMotiveMaxLevelByTableID(motiveTableID)
    Refine = self.PreviewSystem:GetMotiveMaxRefineByTableID(motiveTableID)
  end
  self.MotiveInfo:SetMotiveTableID(motiveTableID, Level, Refine)
  self.MotiveCard:SetMotiveTableID(motiveTableID, Level, Refine)
end

function c_UMG_CharacterShowPreview_Main:UpdateNavigationContext()
  if self.WidgetBP.CharMotive_Info.SPScrollBox:GetSPScrollOffsetOfEnd() > 0 then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
  else
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, true)
  end
end

function c_UMG_CharacterShowPreview_Main:BindEvent_UMG_Common_Top_Character_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if not self.PreviewSystem then
    return
  end
  self.PreviewSystem:CloseMotivePreviewFrame()
end

function c_UMG_CharacterShowPreview_Main:BindEvent_Btn_Preview_Btn_ClickArea_OnClicked()
  if not self.PreviewSystem then
    return
  end
  local bPreviewMaxLevel = not self.PreviewSystem:GetIsPreviewMaxLevel()
  self.PreviewSystem:SetIsPreviewMaxLevel(bPreviewMaxLevel)
  if bPreviewMaxLevel then
    self.WidgetBP.Btn_Preview:PlayAnimation(self.WidgetBP.Btn_Preview.Switch)
  else
    self.WidgetBP.Btn_Preview:PlayAnimationReverse(self.WidgetBP.Btn_Preview.Switch)
  end
  self.WidgetBP.CharMotive_Info:PlayAnimation(self.WidgetBP.CharMotive_Info.Switch_In)
  self:UpdateContent()
  self:ReportMotivePreview(3)
end

function c_UMG_CharacterShowPreview_Main:BindEvent_BtnView_ButtonClickedEvent()
  self.ViewModel:OpenWidget("UMG_CharacterMotive_ShowCard")
  self:ReportMotivePreview(2)
end

function c_UMG_CharacterShowPreview_Main:BindEvent_Btn_ViewPortrait_ButtonClickedEvent()
  self.ViewModel:OpenWidget("UMG_CharacterMotive_ShowCard")
  self:ReportMotivePreview(2)
end

function c_UMG_CharacterShowPreview_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
end

function c_UMG_CharacterShowPreview_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_Character_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_CharacterShowPreview_Main:GetCurSelectIndex()
  local CurItemID = self.PreviewSystem:GetCurPreviewID()
  local CurIndex
  for k, v in ipairs(self.PreviewItemIDList or {}) do
    if v == CurItemID then
      CurIndex = k
      break
    end
  end
  return CurIndex
end

function c_UMG_CharacterShowPreview_Main:OnSelectNext(bIsRight)
  local CurIndex = self:GetCurSelectIndex()
  if not CurIndex or CurIndex <= 0 then
    return false
  end
  local TargetIndex
  if bIsRight then
    if self.PreviewItemIDList[CurIndex + 1] then
      TargetIndex = CurIndex + 1
    end
  elseif self.PreviewItemIDList[CurIndex - 1] then
    TargetIndex = CurIndex - 1
  end
  if not TargetIndex then
    return false
  end
  self:OnClickedIcon(_, TargetIndex)
  return true
end

function c_UMG_CharacterShowPreview_Main:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    self:SetWidgetLuaBindingValue("UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Left_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Right_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_Preview_Key_L_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Btn_ViewPortrait_Key_Console_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.UMG_Common_Top_Character.UMG_Common_Character_Tab_PC.UMG_InputPrompt_Left:WBPSetText("<img id=\"Gamepad_LeftShoulder\"/>")
    self.WidgetBP.UMG_Common_Top_Character.UMG_Common_Character_Tab_PC.UMG_InputPrompt_Right:WBPSetText("<img id=\"Gamepad_RightShoulder\"/>")
    self.WidgetBP.Btn_Preview.Key_L:WBPSetText("<img id=\"Gamepad_FaceButton_Top\"/>")
    self.WidgetBP.Btn_ViewPortrait.Key_Console:WBPSetText("<img id=\"Gamepad_FaceButton_Left\"/>")
    self:UpdateNavigationContext()
  else
    self:SetWidgetLuaBindingValue("UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Left_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Right_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Preview_Key_L_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Preview_Key_L_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_ViewPortrait_Key_Console_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterShowPreview_Main:ReportMotivePreview(point)
  if not self.PreviewSystem then
    return
  end
  local motiveTableID = self.PreviewSystem:GetCurPreviewID()
  if not motiveTableID or motiveTableID <= 0 then
    return
  end
  _SP.Logger.LogWithGFrameNumber("c_UMG_CharacterShowPreview_Main:ReportMotivePreview: preview_weapon_id = %s, preview_content = %s", tostring(motiveTableID), tostring(point))
  local track_system = _SP.TrackSystem
  local track_config = track_system.Config
  local event_data = track_system:GetEventDataFromPool()
  event_data.preview_weapon_id = motiveTableID
  event_data.preview_content = point
  track_system:ActiveFunctionalTrack(track_config.Event_ID.Click, track_config.CategoryType.Weapon_Preview, track_config.SubCategoryType.Weapon_Preview, event_data)
end

return c_UMG_CharacterShowPreview_Main
