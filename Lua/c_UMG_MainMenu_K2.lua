local c_UMG_MainMenu_K2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local MaxBtnNum = 10
local PageViewName = "PageView_"

function c_UMG_MainMenu_K2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PlayerName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MainMenu_Reputation_Text_Reputation_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MainMenu_Reputation_ProgressBar_Exp_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    MainMenu_Reputation_Text_Exp_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NextPage_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MainMenu_Time_Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PrevPage_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerTitle_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_RoundText_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MainMenu_Peril_Text_Perrl_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PlayerHead_Overlay_Level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_Protagonist_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    InputPrompt_PlayerHead = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MainMenu_Peril_Text_Perrl_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PlayerTitle_Empty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerTitle_Equipped_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_PlayerHead_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MainMenu_Reputation_Text_Reputation_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MainMenu_Reputation_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MainMenu_Peril_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MainMenu_Time_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_SecFuncEntry_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_ReturnLoginBtn_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PageView_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PageView_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_PrevPage_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_NextPage_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_RoundText_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.Modules = {}
  self.Modules.SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if not self.Modules.SystemFunctionController then
    _SP.Logger.LogError("c_UMG_MainMenu:OnInitialize SystemFunctionControllerModule is nil")
    return
  end
  self.Modules.GameBigWorldTime = self:GetOtherSubModule("GameBigWorldTime")
  self.Modules.QuickWheel = self:GetOtherSubModule("QuickWheelModule")
  self.Modules.RedDotUI = self:GetOtherSubModule("RedDotUI")
  self.Modules.PlayerDetail = self:GetOtherSubModule("PlayerDetailDataModule")
  local popupModule = self:GetOtherSubModule("Popup")
  if popupModule then
    self.PopupSystem = popupModule:GetSubModuleSystem("PopupSystem")
  end
  self.WidgetBP.MainMenu_Reputation.Text_Reputation_Title:SetText(self:GetTextUseID(1100770004))
  self:SetWidgetLuaBindingLocalizedText("MainMenu_Peril_Text_Perrl_Title_Text", 1010100003)
  self:SetWidgetLuaBindingLocalizedText("Btn_RoundText_Text_Info_Text", 1010300258)
  self:SetWidgetLuaBindingValue("PlayerHead_Overlay_Level_Visibility", UE.ESlateVisibility.Collapsed)
  local PathInfos = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MainMenuPathTable)
  if PathInfos and PathInfos[4] then
    self.IconPath = PathInfos[4].IconPath
  else
    _SP.Logger.LogCfgError("C_MainMenuPathTable", nil, nil, "c_UMG_MainMenu:InitButtonInfos MainMenuPathTable[4].IconPath is nil")
  end
  self.WidgetBP.PageView_Left:BindLinkedView(self.WidgetBP.PageView_Right)
  self.PageView_OnDragStart_Left = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.PageView_Left.OnDragStart, self, self.OnDragStart_Left)
  self.PageView_OnDragEnd_Left = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.PageView_Left.OnSnapFinished, self, self.OnDragEnd)
  self.PageView_OnDragStart_Right = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.PageView_Right.OnDragStart, self, self.OnDragStart_Right)
  self.PageView_OnDragEnd_Right = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.PageView_Right.OnSnapFinished, self, self.OnDragEnd)
  self.BtnOnClicked_Close = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_Top_OnlyClose.UMG_Common_Btn_CloseGroup.Btn_ClickArea.OnReleased, self, self.BindEvent_Close_ButtonClickedEvent)
  if self.WidgetBP then
    if self.WidgetBP.Btn_NextPage then
      _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_NextPage, 1)
    end
    if self.WidgetBP.Btn_PrevPage then
      _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_PrevPage, 1)
    end
  end
end

function c_UMG_MainMenu_K2:OnUnInitialize()
  self:_UnRegisterLevelRewardRedDot()
  if self.PageView_OnDragStart_Left then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.PageView_OnDragStart_Left)
  end
  if self.PageView_OnDragEnd_Left then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.PageView_OnDragEnd_Left)
  end
  if self.PageView_OnDragStart_Right then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.PageView_OnDragStart_Right)
  end
  if self.PageView_OnDragEnd_Right then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.PageView_OnDragEnd_Right)
  end
  if self.BtnOnClicked_Close then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnOnClicked_Close)
    self.BtnOnClicked_Close = nil
  end
end

function c_UMG_MainMenu_K2:OnShow()
  self.PendingFocusJumpID = nil
  self.MenuBtnReady = false
  self:_UnRegisterLevelRewardRedDot()
  if self.Modules.RedDotUI and self.WidgetBP.MainMenu_Reputation then
    self._LevelRewardRedDotRegisterId = self.Modules.RedDotUI:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.LevelReward_Reward, self.WidgetBP.MainMenu_Reputation.RedDot)
  end
  self.NowPage = 1
  self.Drag_Right = false
  self.Drag_Lift = false
  local JumpData = self.ParentSubModule:GetNeedJumpData()
  if JumpData then
    self:JumpToFuncBtn(JumpData.JumpID, JumpData.PageIndex, JumpData.IsForce)
    self.ParentSubModule:ClearNeedJumpData()
  end
  _SP.MusicManager:RepostMap(nil, "MainMenuShow")
  self:RegisterUniFallView()
  self:RegisterUpdateWorldTime()
  self:UpdatePlayerInfo()
  self:InitMenuBtn()
  self.MenuBtnReady = true
  if self.PendingFocusJumpID then
    self:RequestFocusReturnBtn(self.PendingFocusJumpID)
  end
  self.CommonAnimationHandleID = self:RegisterCommonOutAnimationEndDelegate(self, self.OnPlayCommonOutAnimEnd)
  local args = {
    WidgetBP = self.WidgetBP.UMG_MainMenu_Bg,
    AnimationName = "Normal_In"
  }
  self:PlayUserWidgetAnimation(args)
  self:RegisterRedDotWidgetToRedDotModule(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.MainMenu_Socialization, self.WidgetBP.PlayerHead.UMG_Common_RedDot)
end

function c_UMG_MainMenu_K2:OnHidden()
  self:_UnRegisterLevelRewardRedDot()
  self:ClearAllCreatedCoreFuncList()
  self:UnRegisterUpdateWorldTime()
  self:UnRegisterUniFallView()
  self:DestroyPageRedDot()
  self:DestroyLoadedWidget()
end

function c_UMG_MainMenu_K2:RegisterUniFallView()
  self:UnRegisterUniFallView()
  self.UniFallViewHand.Bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_SecFuncEntry.BP_OnEntryInitialized, self, self.OnUniFallViewInitialized)
  self.UniFallViewHand.UnBind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_SecFuncEntry.BP_OnEntryReleased, self, self.OnUniFallViewReleased)
end

function c_UMG_MainMenu_K2:UnRegisterUniFallView()
  if self.UniFallViewHand then
    if self.UniFallViewHand.Bind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewHand.Bind)
    end
    if self.UniFallViewHand.UnBind then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewHand.UnBind)
    end
  end
  if self.BtnOnClicked_Top then
    for key, value in pairs(self.BtnOnClicked_Top) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
    end
  end
  self.BtnOnClicked_Top = {}
  self.UniFallViewHand = {}
end

function c_UMG_MainMenu_K2:OnUniFallViewInitialized(_, Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  local BtnInfo = self.MenuBtnInfos_Top[Index]
  if BtnInfo then
    self:RegisterRedDotWidgetToRedDotModule(BtnInfo.RedDotID, Widget.RedDot)
    if Widget.Img_Icon then
      local IconPath = self.IconPath .. BtnInfo.IconName .. "." .. BtnInfo.IconName
      self:LoadIcon(IconPath, self, self.OnLoadImageIcon, Widget.Img_Icon, Index)
    end
    if Widget.Img_Icon_Hover then
      local IconPath = self.IconPath .. BtnInfo.IconName .. "_hover." .. BtnInfo.IconName .. "_hover"
      self:LoadIcon(IconPath, self, self.OnLoadImageIcon, Widget.Img_Icon_Hover)
    end
    self.BtnOnClicked_Top[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnReleased, self, self.OnReleasedTopBtn, Index)
    if BtnInfo.JumpID and Widget.Btn_Click then
      self:TryFocusPendingJump(BtnInfo.JumpID, Widget.Btn_Click)
    end
  end
end

function c_UMG_MainMenu_K2:OnUniFallViewReleased(_, Index, Widget)
  Index = Index + 1
  if self.BtnOnClicked_Top[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnOnClicked_Top[Index])
  end
end

function c_UMG_MainMenu_K2:OnReleasedTopBtn(_, Index)
  local BtnInfo = self.MenuBtnInfos_Top[Index]
  if not BtnInfo then
    return
  end
  if BtnInfo.JumpID and _SP.SystemFunctionController:IsSystemJumpUnlock(BtnInfo.JumpID) then
    if BtnInfo.FucKey then
      local ok, result = pcall(self[BtnInfo.FucKey], self)
      if not ok then
        _SP.Logger.LogError("c_UMG_MainMenu_K2:OnReleasedTopBtn \233\162\157\229\164\150\230\150\185\230\179\149\229\135\186\233\148\153 JumpID:" .. tostring(BtnInfo.JumpID))
        _SP.Logger.LogError(tostring(result))
      end
    end
    self:ReportButtonClick(BtnInfo.JumpID)
    self.ParentSubModule:SetReturnTargetID(BtnInfo.JumpID, self.NowPage)
    _SP.SystemFunctionController:ExecuteSystemJump(BtnInfo.JumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
    return
  end
end

function c_UMG_MainMenu_K2:CreateCoreFuncList()
  if self.UILoadHandle == nil then
    self.UILoadHandle = {}
  end
  if nil == self.UILoadHandleController then
    self.UILoadHandleController = {}
  end
  local Index = #self.UILoadHandle + 1
  local WidgetInfo = {
    WidgetName = "UMG_MainMenu_CoreFuncList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MainMenu/UMG_MainMenu_CoreFuncList.UMG_MainMenu_CoreFuncList_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_MainMenu/Controller/c_UMG_MainMenu_CoreFuncList"
  }
  local WidgetInfoList = {WidgetInfo}
  self.UILoadHandle[Index] = _SP.UIManager:RequestUILoadHandle(WidgetInfoList, self.ParentSubModule, "UMG_MainMenu_CoreFuncList")
  self.UILoadHandle[Index]:BindWidgetCreatedEvent(self, self.OnCoreFuncListWidgetLoaded, Index)
  self.UILoadHandle[Index]:LoadWidget()
  self.UILoadHandle[Index]:CreateWidget()
end

function c_UMG_MainMenu_K2:ClearAllCreatedCoreFuncList()
  if self.UILoadHandle then
    for key, value in pairs(self.UILoadHandle) do
      value:ReleaseAll()
    end
  end
  self.ListBtnList = nil
end

function c_UMG_MainMenu_K2:OnCoreFuncListWidgetLoaded(ControllerIDList, Index)
  if self.CoreFuncListControllerID == nil then
    self.CoreFuncListControllerID = {}
  end
  self.UILoadHandleController[Index] = ControllerIDList
  for _, ControllerID in ipairs(ControllerIDList) do
    local Length = #self.CoreFuncListControllerID + 1
    self.CoreFuncListControllerID[Length] = ControllerID
    local WidgetLuaObject = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
    if nil == WidgetLuaObject then
      _SP.Logger.Log("c_UMG_MainMenu_K2:OnCoreFuncListWidgetLoaded WidgetLuaObject == nil")
    else
      local SlotIndex = Length - 1
      local Page = math.floor(SlotIndex / 2) + 1
      local Type = 0 == SlotIndex % 2 and "Left" or "Right"
      local ButtonInfos = self.MenuBtnInfos[Page]
      if nil == ButtonInfos then
        _SP.Logger.Log("c_UMG_MainMenu_K2:OnCoreFuncListWidgetLoaded ButtonInfos == nil, SlotIndex:%s", tostring(SlotIndex))
      else
        _SP.UIUtil.AddChildToPanel(self.WidgetBP[PageViewName .. Type], self.WidgetBP, self.ControllerID, WidgetLuaObject.WidgetBP, ControllerID)
        if not self.ListBtnList then
          self.ListBtnList = {
            Left = {},
            Right = {}
          }
        end
        self.ListBtnList[Type][#self.ListBtnList[Type] + 1] = WidgetLuaObject
        WidgetLuaObject:SetCoreFuncListData(ButtonInfos[Type], self, Type)
        WidgetLuaObject.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        if self.NeedJumpData then
          if 1 == SlotIndex % 2 and Page >= self.NeedJumpData.PageIndex then
            self:JumpToPage(self.NeedJumpData.PageIndex, self.JumpIsForce)
            self:UpdataPageShow(nil, self.NeedJumpData.PageIndex - 1)
            self.NeedJumpData = nil
            self.JumpIsForce = nil
          end
        elseif 1 == SlotIndex and 1 == Page then
          self:JumpToPage(1)
        end
      end
    end
  end
end

function c_UMG_MainMenu_K2:DestroyLoadedWidget()
  for Index, WidgetHandle in pairs(self.UILoadHandle) do
    WidgetHandle:DestroyWidget(self.UILoadHandleController[Index])
    WidgetHandle:ReleaseAll()
  end
end

function c_UMG_MainMenu_K2:GetWidgetByJumpID(JumpID)
  _SP.Logger.Log("c_UMG_MainMenu_K2:GetWidgetByJumpID \229\176\157\232\175\149\230\159\165\230\137\190 JumpID = " .. tostring(JumpID))
  if self.JumpID ~= JumpID then
    self.JumpID = JumpID
    self:JumpToFuncBtn(JumpID, 1, true)
  end
  local Widget = self:TryGetFuncBtn(JumpID)
  if Widget then
    _SP.UIManager:SwitchFocus(Widget, true, true)
    _SP.Logger.Log("c_UMG_MainMenu_K2:GetWidgetByJumpID \230\159\165\230\137\190\229\136\176\231\155\174\230\160\135\230\142\167\228\187\182 JumpID = " .. tostring(JumpID))
  end
  return Widget
end

function c_UMG_MainMenu_K2:TryGetFuncBtn(JumpID)
  if self.JumpTable and self.JumpTable[JumpID] then
    local Type = self.JumpTable[JumpID].Type
    local PageIndex = self.JumpTable[JumpID].PageIndex
    local Index = self.JumpTable[JumpID].Index
    if self.ListBtnList and self.ListBtnList[Type] and self.ListBtnList[Type][PageIndex] then
      return self.ListBtnList[Type][PageIndex]:TryGetBtnWidgetByIndex(Index)
    end
  elseif self.TopBtnIndex and self.TopBtnIndex[JumpID] then
    local Widget = self.WidgetBP.UniFallView_SecFuncEntry:GetEntryWidgetFromItem(self.TopBtnIndex[JumpID] - 1)
    if Widget then
      return Widget.Btn_Click
    end
  end
  return nil
end

function c_UMG_MainMenu_K2:JumpToFuncBtn(JumpID, PageIndex, IsForce)
  local JumpToPage = PageIndex or 1
  JumpToPage = math.min(self.MaxPage, JumpToPage)
  if self.JumpTable and JumpID and self.JumpTable[JumpID] then
    JumpToPage = self.JumpTable[JumpID].PageIndex
  end
  if JumpToPage <= self.WidgetBP.PageView_Left:GetPageCount() and JumpToPage <= self.WidgetBP.PageView_Right:GetPageCount() then
    self:JumpToPage(JumpToPage, IsForce)
  else
    self.JumpIsForce = IsForce
    self.NeedJumpData = self.JumpTable[JumpID] or {
      Type = "Left",
      PageIndex = JumpToPage,
      Index = 1
    }
  end
  self:RequestFocusReturnBtn(JumpID)
end

function c_UMG_MainMenu_K2:IsGamepadInput()
  return _SP.GameSettingSystem:GetCurrentInputDevice() == UE.EHardwareDevicePrimaryType.Gamepad
end

function c_UMG_MainMenu_K2:RequestFocusReturnBtn(JumpID)
  if not JumpID or not self:IsGamepadInput() then
    return
  end
  if not self.MenuBtnReady then
    self.PendingFocusJumpID = JumpID
    return
  end
  local InBottomList = self.JumpTable and self.JumpTable[JumpID]
  local InTopList = self.TopBtnIndex and self.TopBtnIndex[JumpID]
  if not InBottomList and not InTopList then
    if self.PendingFocusJumpID == JumpID then
      self.PendingFocusJumpID = nil
    end
    return
  end
  local Widget = self:TryGetFuncBtn(JumpID)
  if Widget then
    _SP.UIManager:SwitchFocus(Widget, true, true)
    self.PendingFocusJumpID = nil
  else
    self.PendingFocusJumpID = JumpID
  end
end

function c_UMG_MainMenu_K2:TryFocusPendingJump(JumpID, Widget)
  if self.PendingFocusJumpID == nil or self.PendingFocusJumpID ~= JumpID then
    return
  end
  if not self:IsGamepadInput() or nil == Widget then
    self.PendingFocusJumpID = nil
    return
  end
  _SP.UIManager:SwitchFocus(Widget, true, true)
  self.PendingFocusJumpID = nil
end

function c_UMG_MainMenu_K2:JumpToPage(InPage, IsForce)
  local Page = InPage - 1
  if Page > self.MaxPage - 1 or Page < 0 then
    Page = 0
  end
  local OldPage = self.WidgetBP.PageView_Left:GetCurrentPage()
  if OldPage == self.WidgetBP.PageView_Right:GetCurrentPage() and OldPage == Page then
    return false
  end
  if IsForce then
    self.WidgetBP.PageView_Left:SetInitPage(Page)
    self.WidgetBP.PageView_Right:SetInitPage(Page)
  else
    self.WidgetBP.PageView_Left:TurnToPage(Page)
    self.WidgetBP.PageView_Right:TurnToPage(Page)
  end
  return true
end

function c_UMG_MainMenu_K2:UpdataPageShow(_, Page)
  if self.IsDragStart then
    return
  end
  self.NowPage = Page + 1
  if 0 == Page then
    self:SetWidgetLuaBindingValue("PrevPage_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("PrevPage_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if Page >= self.MaxPage - 1 then
    self:SetWidgetLuaBindingValue("NextPage_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("NextPage_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:UpdatePageRedDot(Page)
end

function c_UMG_MainMenu_K2:OnJumpToNextPage()
  if self.IsDragStart then
    return false
  end
  local OldPage = self.WidgetBP.PageView_Left:GetCurrentPage() + 1
  if OldPage >= #self.MenuBtnInfos then
    return false
  end
  return self:JumpToPage(OldPage + 1)
end

function c_UMG_MainMenu_K2:OnJumpToPrePage()
  if self.IsDragStart then
    return false
  end
  local OldPage = self.WidgetBP.PageView_Left:GetCurrentPage() + 1
  if 0 == OldPage then
    return false
  end
  return self:JumpToPage(OldPage - 1)
end

function c_UMG_MainMenu_K2:OnDragStart_Left()
  if self.Drag_Right then
    return
  end
  self.Drag_Lift = true
  self:SetWidgetLuaBindingValue("PageView_Right_Visibility", UE.ESlateVisibility.HitTestInvisible)
  self:OnDragStart()
end

function c_UMG_MainMenu_K2:OnDragStart_Right()
  if self.Drag_Left then
    return
  end
  self.Drag_Right = true
  self:SetWidgetLuaBindingValue("PageView_Left_Visibility", UE.ESlateVisibility.HitTestInvisible)
  self:OnDragStart()
end

function c_UMG_MainMenu_K2:OnDragStart()
  self.IsDragStart = true
  self:SetWidgetLuaBindingValue("PrevPage_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("NextPage_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_MainMenu_K2:OnDragEnd()
  self.IsDragStart = false
  self:UpdataPageShow(nil, self.WidgetBP.PageView_Left:GetCurrentPage())
  self.Drag_Right = false
  self.Drag_Lift = false
  self:SetWidgetLuaBindingValue("PageView_Left_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("PageView_Right_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_MainMenu_K2:InitMenuBtn()
  self.JumpTable = {}
  local MenuBtnTable_Left, MenuBtnTable_Right, MenuBtnTable_Top = self.ParentSubModule.LeftButtonInfos or {}, self.ParentSubModule.RightButtonInfos or {}, self.ParentSubModule.TopButtonInfos or {}
  self.MenuBtnInfos_Left = self:CheckUnlockButtonInfos(MenuBtnTable_Left)
  self.MenuBtnInfos_Right = self:CheckUnlockButtonInfos(MenuBtnTable_Right)
  self.MenuBtnInfos_Top = self:CheckUnlockButtonInfos(MenuBtnTable_Top)
  self.MenuBtnInfos = self:CalculatePageInformation(self.MenuBtnInfos_Left, self.MenuBtnInfos_Right)
  self:UpdatePageRedDot(0)
  self.TopBtnIndex = {}
  for k, ButtonInfo in ipairs(self.MenuBtnInfos_Top) do
    if ButtonInfo.JumpID then
      self.TopBtnIndex[ButtonInfo.JumpID] = k
    end
  end
  self.MaxPage = #self.MenuBtnInfos
  for Page = 1, self.MaxPage * 2 do
    self:CreateCoreFuncList()
  end
  self:SetWidgetLuaBindingValue("PrevPage_Visibility", UE.ESlateVisibility.Collapsed)
  if self.MaxPage > 1 then
    self:SetWidgetLuaBindingValue("NextPage_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("NextPage_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if self.WidgetBP.UniFallView_SecFuncEntry then
    self.WidgetBP.UniFallView_SecFuncEntry:BP_SetListItems(#self.MenuBtnInfos_Top)
  end
end

function c_UMG_MainMenu_K2:CheckUnlockButtonInfos(ButtonInfos)
  local EnableButtons = {}
  for k, ButtonInfo in ipairs(ButtonInfos) do
    if ButtonInfo.JumpID then
      local bInUnlockMainModule = _SP.SystemFunctionController:IsSystemJumpValid(ButtonInfo.JumpID)
      if bInUnlockMainModule then
        local isUnlock = _SP.SystemFunctionController:IsSystemJumpUnlock(ButtonInfo.JumpID)
        if isUnlock then
          EnableButtons[#EnableButtons + 1] = ButtonInfo
        end
        _SP.Logger.LogFormat("c_UMG_MainMenu:CheckUnlockButtonInfos : JumpID %s isUnlock = %s", tostring(ButtonInfo.JumpID), tostring(isUnlock))
      end
    elseif ButtonInfo.FucKey then
      EnableButtons[#EnableButtons + 1] = ButtonInfo
    end
  end
  table.sort(EnableButtons, function(a, b)
    return a.Priority < b.Priority
  end)
  return EnableButtons
end

function c_UMG_MainMenu_K2:CalculatePageInformation(LeftBtnInfos, RightBtnInfos)
  local PageInfo = {}
  self.PageRedTypes = {}
  local PageInfo_Left = self:CalculatePageInfo_OneSide(LeftBtnInfos, "Left")
  local PageInfo_Right = self:CalculatePageInfo_OneSide(RightBtnInfos, "Right")
  local MaxPage = math.max(#PageInfo_Left, #PageInfo_Right)
  self:BuildPageRedTypesMap(MaxPage)
  for i = 1, MaxPage do
    PageInfo[i] = {}
    PageInfo[i].Left = PageInfo_Left[i] or self:CreateArrayWithDefault(MaxBtnNum, {Nil = true})
    PageInfo[i].Right = PageInfo_Right[i] or self:CreateArrayWithDefault(MaxBtnNum, {Nil = true})
  end
  return PageInfo
end

function c_UMG_MainMenu_K2:CalculatePageInfo_OneSide(BtnInfos, Type)
  local PageInfo = {}
  local PageIndex = 1
  local Index = 0
  PageInfo[PageIndex] = {}
  if not self.PageRedTypes then
    self.PageRedTypes = {}
  end
  for _, BtnInfo in pairs(BtnInfos) do
    local SlotCount = 1
    if BtnInfo.hasDoubleIcon then
      SlotCount = SlotCount + BtnInfo.hasDoubleIcon
    end
    if Index + SlotCount > MaxBtnNum then
      for _ = Index + 1, MaxBtnNum do
        table.insert(PageInfo[PageIndex], {Nil = true})
      end
      PageIndex = PageIndex + 1
      PageInfo[PageIndex] = {}
      Index = 0
    elseif Index + SlotCount > MaxBtnNum / 2 and Index <= MaxBtnNum / 2 then
      Index = 5
    end
    local PageRedType = self.Modules.RedDotUI:GetRedDotNodeCurrentStyleByRedDotEnum(BtnInfo.RedDotID)
    if PageRedType then
      if not self.PageRedTypes[PageIndex] then
        self.PageRedTypes[PageIndex] = {}
      end
      self.PageRedTypes[PageIndex][PageRedType] = true
    end
    local CopyBtnInfo = {}
    _SP.DeepCopyTable(BtnInfo, CopyBtnInfo)
    CopyBtnInfo.Start = Index + 1
    table.insert(PageInfo[PageIndex], CopyBtnInfo)
    Index = Index + SlotCount
    if BtnInfo.JumpID then
      self.JumpTable[BtnInfo.JumpID] = {
        Type = Type,
        PageIndex = PageIndex,
        Index = #PageInfo[PageIndex]
      }
    end
  end
  for _ = Index + 1, MaxBtnNum do
    table.insert(PageInfo[PageIndex], {Nil = true})
  end
  return PageInfo
end

function c_UMG_MainMenu_K2:RegisterUpdateWorldTime()
  if self.Modules.GameBigWorldTime then
    local time = self.Modules.GameBigWorldTime:GetCurrentGameTime()
    self:UpdateTime(time)
    self:UpdateGameWeather()
    self.TimeChangeListener = self.Modules.GameBigWorldTime:RegisterGameTimeChange(self, self.UpdateTime)
    self.WeatherChangeListener = self.Modules.GameBigWorldTime:RegisterGameWeatherChange(self, self.UpdateGameWeather)
  end
end

function c_UMG_MainMenu_K2:UnRegisterUpdateWorldTime()
  if self.Modules.GameBigWorldTime and self.TimeChangeListener then
    self.Modules.GameBigWorldTime:UnregisterGameTimeChange(self.TimeChangeListener)
    self.TimeChangeListener = nil
    self.Modules.GameBigWorldTime:UnregisterGameWeatherChange(self.WeatherChangeListener)
    self.WeatherChangeListener = nil
  end
end

function c_UMG_MainMenu_K2:UpdateTime(newTime)
  if not newTime then
    return
  end
  if newTime < 0 or newTime >= 1440 then
    return
  end
  local hour = newTime // 60
  local min = newTime % 60
  local timeStr = string.format("%d:%02d", hour, min)
  self:SetWidgetLuaBindingValue("MainMenu_Time_Text_Time_Text", timeStr)
end

function c_UMG_MainMenu_K2:UpdateGameWeather()
  if not self.Modules.GameBigWorldTime then
    return
  end
  local TimePeriod = self.Modules.GameBigWorldTime:GetCurrentGameTimePeriod()
  local Weather = self.Modules.GameBigWorldTime:GetCurrentGameWeather()
  local Path = "/Game/UI/Common/Atlas/Icon/Weather/icon_hud_time_weather_sunrise.icon_hud_time_weather_sunrise"
  for key, value in pairs(_SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GameWeather)) do
    if value.PeriodID == TimePeriod and value.Weather_Type == Weather then
      Path = value.Icon
      break
    end
  end
  self:LoadIcon(Path, self, self.OnLoadImageIcon, self.WidgetBP.MainMenu_Time.Img_Weather)
end

function c_UMG_MainMenu_K2:UpdatePlayerInfo()
  self:UpdatePlayName()
  self:UpdateLevel()
  self:UpdateWorldLevel()
  self:InitMainCharacterImage()
  local PlayerDetailModule = self:GetOtherSubModule("Socialization")
  if PlayerDetailModule then
    local HandIconID = PlayerDetailModule:GetPlayerHeadIconID()
    local HeadFrameID = PlayerDetailModule:GetPlayerHeadFrameID()
    local TitleID = PlayerDetailModule:GetPlayerTitleID()
    local P_HeadIconTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HeadIconTable)
    local P_HeadFrameTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HeadFrameTable)
    local P_TitleTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TitleTable)
    if P_HeadIconTable[HandIconID] then
      self:LoadIcon(P_HeadIconTable[HandIconID].AssetPath, self, self.OnLoadImageIcon, self.WidgetBP.PlayerHead.Img_PlayerHead)
    end
    if P_HeadFrameTable[HeadFrameID] then
      self:LoadIcon(P_HeadFrameTable[HeadFrameID].AssetPath, self, self.OnLoadImageIcon, self.WidgetBP.PlayerHead.Img_Frame)
    end
    if TitleID and P_TitleTable[TitleID] then
      self:SetWidgetLuaBindingValue("PlayerTitle_Empty_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("PlayerTitle_Equipped_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("PlayerTitle_Text_Title_Text", self:GetTextUseID(P_TitleTable[TitleID].Text))
      self:LoadIcon(P_TitleTable[TitleID].AssetPath, self, self.OnLoadImageIcon, self.WidgetBP.PlayerTitle.Img_Bg, "Title")
    else
      self:SetWidgetLuaBindingValue("PlayerTitle_Empty_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("PlayerTitle_Equipped_Visibility", UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_MainMenu_K2:InitMainCharacterImage()
  local PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailModule then
    _SP.Logger.LogWarn("c_UMG_MainMenu:InitMainCharacterImage PlayerDetailModule is nil")
    return
  end
  local playerInfo = _SP.NetWork:GetPlayerInfo()
  if not playerInfo then
    _SP.Logger.LogWarn("c_UMG_MainMenu:InitMainCharacterImage playerInfo is nil")
    return
  end
  local gender = playerInfo.gender
  local activeIndex = gender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE and 1 or 0
  self:SetWidgetLuaBindingValue("Switcher_Protagonist_ActiveWidgetIndex", activeIndex)
end

function c_UMG_MainMenu_K2:UpdatePlayName()
  local playerInfo = _SP.NetWork:GetPlayerInfo()
  local playName = "Player"
  if playerInfo then
    playName = playerInfo.role_name
  end
  self:SetWidgetLuaBindingValue("PlayerName", playName)
end

function c_UMG_MainMenu_K2:UpdateLevel()
  local level, exp = _SP.NetWork:GetPlayerTeamLevel()
  local maxExp = self:GetExpMaxByLevel(level)
  local Expstr = ""
  local ExpBar = 0
  if self:IsMaxLevel(level) then
    self:SetWidgetLuaBindingLocalizedText("MaxExp", 1900999046)
    ExpBar = 1
  else
    Expstr = self:GetTextUseID(1000100050, exp, maxExp)
    ExpBar = exp / maxExp
  end
  self:SetWidgetLuaBindingValue("MainMenu_Reputation_Text_Reputation_Level_Text", level)
  self:SetWidgetLuaBindingValue("MainMenu_Reputation_Text_Exp_Text", Expstr)
  self:SetWidgetLuaBindingValue("MainMenu_Reputation_ProgressBar_Exp_Percent", ExpBar)
end

function c_UMG_MainMenu_K2:UpdateWorldLevel()
  local worldLevel = _SP.NetWork:GetWorldLevelMax()
  self:SetWidgetLuaBindingValue("MainMenu_Peril_Text_Perrl_Level_Text", tostring(worldLevel))
end

function c_UMG_MainMenu_K2:_UnRegisterLevelRewardRedDot()
  if self._LevelRewardRedDotRegisterId ~= nil then
    if self.Modules and self.Modules.RedDotUI then
      self.Modules.RedDotUI:UnRegisterRedDotWidgetByRegisterID(self._LevelRewardRedDotRegisterId)
    end
    self._LevelRewardRedDotRegisterId = nil
  end
end

function c_UMG_MainMenu_K2:RegisterRedDotWidgetToRedDotModule(RedDotConfigType, Widget)
  if not Widget then
    return
  end
  if self.Modules.RedDotUI then
    if self.RedDotWidgetRegisterIDList == nil then
      self.RedDotWidgetRegisterIDList = {}
    end
    self.RedDotWidgetRegisterIDList[#self.RedDotWidgetRegisterIDList + 1] = self.Modules.RedDotUI:RegisterRedDotWidget(RedDotConfigType, Widget)
    local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
    if RedDotConfigType == RedDotClientConfigType.MainMenu_Bag then
      self.RedDotWidgetRegisterIDList[#self.RedDotWidgetRegisterIDList + 1] = self.Modules.RedDotUI:RegisterRedDotWidget(RedDotClientConfigType.MainMenu_Bag_Time, Widget)
    end
  end
end

function c_UMG_MainMenu_K2:UnRegisterAllRedDotWidget()
  if not self.Modules.RedDotUI then
    return
  end
  for i = 1, #self.RedDotWidgetRegisterIDList do
    self.Modules.RedDotUI:UnRegisterRedDotWidgetByRegisterID(self.RedDotWidgetRegisterIDList[i])
  end
  self.RedDotWidgetRegisterIDList = {}
end

function c_UMG_MainMenu_K2:OnPlayCommonOutAnimEnd()
  self:UnRegisterAllRedDotWidget()
  if self.CommonAnimationHandleID then
    self:UnRegisterCommonOutAnimationEndDelegate(self.CommonAnimationHandleID)
    self.CommonAnimationHandleID = nil
  end
end

function c_UMG_MainMenu_K2:BuildPageRedTypesMap(InMaxPage)
  local N = InMaxPage
  self.PageRedTypesMap = {}
  for i = 1, N do
    self.PageRedTypesMap[i] = {
      Prev = {},
      Next = {}
    }
  end
  local Acc = {}
  for i = 1, N do
    for k in pairs(Acc) do
      self.PageRedTypesMap[i].Prev[k] = true
    end
    local Cur = self.PageRedTypes[i]
    if Cur then
      for k in pairs(Cur) do
        Acc[k] = true
      end
    end
  end
  Acc = {}
  for i = N, 1, -1 do
    for k in pairs(Acc) do
      self.PageRedTypesMap[i].Next[k] = true
    end
    local Cur = self.PageRedTypes[i]
    if Cur then
      for k in pairs(Cur) do
        Acc[k] = true
      end
    end
  end
end

function c_UMG_MainMenu_K2:UpdatePageRedDot(Page)
  if Page < 0 or Page > (self.MaxPage or 0) or not self.PageRedTypesMap then
    return
  end
  local Info = self.PageRedTypesMap and self.PageRedTypesMap[Page + 1]
  if not Info then
    return
  end
  local PrevSet, NextSet = Info.Prev, Info.Next
  local RedDotUI = self.Modules.RedDotUI
  local PrevWidget = self.WidgetBP.RedDot_PrevPage
  local NextWidget = self.WidgetBP.RedDot_NextPage
  if self.PageRedTypes_Prev == nil then
    self.PageRedTypes_Prev = {}
  end
  if nil == self.PageRedTypes_Next then
    self.PageRedTypes_Next = {}
  end
  for RedType in pairs(PrevSet) do
    if not self.PageRedTypes_Prev[RedType] or -1 == self.PageRedTypes_Prev[RedType] then
      self.PageRedTypes_Prev[RedType] = RedDotUI:RequestIndependentRedDotWidget(RedType, PrevWidget)
    end
  end
  for RedType, Handle in pairs(self.PageRedTypes_Prev) do
    if Handle and -1 ~= Handle and not PrevSet[RedType] then
      RedDotUI:RequestDestroyIndependentRedDotWidget(Handle)
      self.PageRedTypes_Prev[RedType] = -1
    end
  end
  for RedType in pairs(NextSet) do
    if not self.PageRedTypes_Next[RedType] or -1 == self.PageRedTypes_Next[RedType] then
      self.PageRedTypes_Next[RedType] = RedDotUI:RequestIndependentRedDotWidget(RedType, NextWidget)
    end
  end
  for RedType, Handle in pairs(self.PageRedTypes_Next) do
    if Handle and -1 ~= Handle and not NextSet[RedType] then
      RedDotUI:RequestDestroyIndependentRedDotWidget(Handle)
      self.PageRedTypes_Next[RedType] = -1
    end
  end
end

function c_UMG_MainMenu_K2:DestroyPageRedDot()
  local RedDotUI = self.Modules.RedDotUI
  for RedType, Handle in pairs(self.PageRedTypes_Prev) do
    if Handle and -1 ~= Handle then
      RedDotUI:RequestDestroyIndependentRedDotWidget(Handle)
      self.PageRedTypes_Prev[RedType] = -1
    end
  end
  for RedType, Handle in pairs(self.PageRedTypes_Next) do
    if Handle and -1 ~= Handle then
      RedDotUI:RequestDestroyIndependentRedDotWidget(Handle)
      self.PageRedTypes_Next[RedType] = -1
    end
  end
end

function c_UMG_MainMenu_K2:Button_GetAwayFromStack_OnButtonClicked()
  self:_RequestGetAwayFromStuck()
end

function c_UMG_MainMenu_K2:BindEvent_MainMenu_ReturnLoginBtn_Btn_Click_OnClicked()
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010100002)
  args.isNotShowClose = true
  args.confirmCallBack = self.Exit
  args.cancelCallBack = self.OnClickCancel
  args.luaObject = self
  self.PopupSystem:OnOpenDialog(args)
end

function c_UMG_MainMenu_K2:Exit()
  self.ParentSubModule:RequestBackToStartUp()
end

function c_UMG_MainMenu_K2:OnClickCancel()
  return
end

function c_UMG_MainMenu_K2:BindEvent_Btn_RoundText_ButtonClickedEvent()
  self:_RequestGetAwayFromStuck()
end

function c_UMG_MainMenu_K2:BindEvent_PlayerHead_ButtonClickedEvent()
  self.ParentSubModule:SetReturnTargetID(nil, self.NowPage)
  _SP.SystemFunctionController:SwitchGroupByUserOperation("SocializationUI", {TabIndex = 1})
end

function c_UMG_MainMenu_K2:BindEvent_PlayerTitle_Btn_PlayerTitle_OnClicked()
  self.ParentSubModule:SetReturnTargetID(nil, self.NowPage)
  _SP.SystemFunctionController:SwitchGroupByUserOperation("ProfileEditUI", {TabIndex = 3})
end

function c_UMG_MainMenu_K2:BindEvent_MainMenu_Time_Btn_Click_OnClicked()
  if _SP.SystemFunctionController:IsSystemJumpUnlock(12401) then
    self.ParentSubModule:SetReturnTargetID(nil, self.NowPage)
    _SP.SystemFunctionController:ExecuteSystemJump(12401, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
  else
    self:ShowToastWidgetByID(1000012137)
  end
end

function c_UMG_MainMenu_K2:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_Close_ButtonClickedEvent()
  return true
end

function c_UMG_MainMenu_K2:BindEvent_Close_ButtonClickedEvent()
  self:ReportButtonClick("exit")
  self.ParentSubModule:CloseMainMenu()
end

function c_UMG_MainMenu_K2:BindEvent_MainMenu_Peril_Btn_Click_OnClicked()
  local FeatrueInfoModule = self:GetOtherSubModule("FeatureInfo")
  if FeatrueInfoModule then
    FeatrueInfoModule:ShowFeatureInfo("WorldLevelRule")
  end
end

function c_UMG_MainMenu_K2:BindEvent_MainMenu_Reputation_Btn_Click_OnClicked()
  self.ParentSubModule:SetReturnTargetID(nil, self.NowPage)
  _SP.SystemFunctionController:SwitchGroupByUserOperation("LevelRewardUI", {})
end

function c_UMG_MainMenu_K2:BindEvent_Btn_PrevPage_ButtonClickedEvent()
  self:OnJumpToPrePage()
end

function c_UMG_MainMenu_K2:BindEvent_Btn_NextPage_ButtonClickedEvent()
  self:OnJumpToNextPage()
end

function c_UMG_MainMenu_K2:CloseMainMenu()
  self:BindEvent_Close_ButtonClickedEvent()
end

function c_UMG_MainMenu_K2:_RequestGetAwayFromStuck()
  self:ReportGetAwayFromStuckClick()
  self.ParentSubModule:RequestGetAwayFromStuck()
end

function c_UMG_MainMenu_K2:OnLoadImageIcon(Texture, ImgWidget, Key)
  if Texture and ImgWidget then
    ImgWidget:SetBrushFromTexture(Texture)
  end
  if "Title" == Key then
    local Material = self.WidgetBP.PlayerTitle.Img_Hover:GetDynamicMaterial()
    if Material then
      Material:SetTextureParameterValue("BaseColorTexture", Texture)
    end
  end
end

function c_UMG_MainMenu_K2:ReportButtonClick(Name)
  if self.Modules.QuickWheel then
    local helper = self.Modules.QuickWheel:GetMenu_TrackHelper()
    if helper then
      local redDotID = self.ParentSubModule:GetRedDotIDByJumpID(Name)
      helper:ReportButtonClick(Name, redDotID)
    end
  end
end

function c_UMG_MainMenu_K2:ReportGetAwayFromStuckClick()
  if self.Modules.QuickWheel then
    local helper = self.Modules.QuickWheel:GetMenu_TrackHelper()
    if helper then
      helper:ReportGetAwayFromStuckClick()
    end
  end
end

function c_UMG_MainMenu_K2:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E then
      return self:OnJumpToNextPage()
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Q then
      return self:OnJumpToPrePage()
    end
  end
  return false
end

function c_UMG_MainMenu_K2:IsMaxLevel(ExpLevel)
  local NextTeamLevel = ExpLevel + 1
  local NextTeamLevelInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TeamLevelTable, NextTeamLevel)
  return nil == NextTeamLevelInfo
end

function c_UMG_MainMenu_K2:GetExpMaxByLevel(ExpLevel)
  local TeamLevelInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TeamLevelTable, ExpLevel)
  if TeamLevelInfo then
    return TeamLevelInfo.require_team_exp
  else
    _SP.Logger.LogCfgError("P_TeamLevelTable", ExpLevel, nil, "c_UMG_MiddleUpPop_AdventureLevelUp_Mobile:GetExpMaxByLevel  TeamLevelTable cannot get Info By team_level:%s ", ExpLevel)
    return nil
  end
end

function c_UMG_MainMenu_K2:ShowToastWidgetByID(trans_index)
  if self.Popup == nil then
    self.Popup = self:GetOtherSubModule("Popup")
  end
  if self.Popup == nil then
    _SP.Logger.LogError("SM_Common_CharacterTraining:ShowToastWidgetByID: Popup module not found")
    return
  end
  self.Popup:ShowToastWidgetByID(trans_index)
end

function c_UMG_MainMenu_K2:CreateArrayWithDefault(length, defaultValue)
  local arr = {}
  for i = 1, length do
    arr[i] = defaultValue
  end
  return arr
end

function c_UMG_MainMenu_K2:GetTextUseID(TextID, ...)
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
  for index, value in ipairs({
    ...
  }) do
    Text = string.gsub(Text, "{" .. index - 1 .. "}", tostring(value or ""))
  end
  return Text
end

function c_UMG_MainMenu_K2:ReplaceButtonIcon(ButtonName)
  return "<img id=\"" .. tostring(ButtonName) .. "\"/>"
end

return c_UMG_MainMenu_K2
