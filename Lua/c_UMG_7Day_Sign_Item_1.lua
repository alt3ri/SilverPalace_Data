local c_UMG_7Day_Sign_Item_1 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local FIRST_PAGE_REWARD_COUNT = 7
local FIRST_PAGE_INDEX = 0
local SECOND_PAGE_INDEX = 1

function c_UMG_7Day_Sign_Item_1:OnInitialize()
  self.SIASystem = self:GetSubModuleSystem("SignInActivityUI")
  self.ItemAnimTime = 0
  self.ActivityNum = 0
  self.RewardTipsBind = {}
  self.RewardClickBind = {}
  self.BindControllerID = {}
  self.ItemTable = {}
  self.ImgTable = {}
  self.BindItemWidgetsLoaded = nil
  self.BindItemWidgetReady = nil
  self.BindItemPageReady = nil
  self.BindItemQueueReset = self.SIASystem:RegisterItemQueueResetDelegate(self, self.OnItemQueueReset)
  self.bIsShowing = false
  self.DisplayGeneration = 0
  self.bItemsClosed = false
  self.PageButtonBind = {}
  self.bHandledFirstPageClaimedAutoScroll = false
  self.LastPageButtonToStart = nil
  self.bWaitingObtainItemsUIOpen = false
  self.CurrentPage = 0
  self.ObtainItemsPopup = self:GetOtherSubModule("ObtainItemsPopup")
  self.ObtainItemsUIOpenBindID = self.ObtainItemsPopup:RegisterOnObtainItemsUIOpenDelegate(self, self.OnObtainItemsUIOpen)
  self.CoreTickHandle = nil
  self.BindRewardUpdate = self.ParentSubModule:RegisterClaimSignInActivityRewardUIDelegate(self, self.OnClaimSignInActivityReward)
  self.ItemAnimTimer = {}
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.RewardRedDotHandles = {}
  self.RedDotWidgetCreateSystem = self.RedDotUIModule:GetSubModuleSystem("RedDotWidgetCreateSystem")
  if self.RedDotWidgetCreateSystem then
    self.RedDotWidgetRegisterId = self.RedDotWidgetCreateSystem:RequestIndependentRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle.Normal, self.WidgetBP.RedDot_Right)
  end
end

function c_UMG_7Day_Sign_Item_1:OnUnInitialize()
  self.bIsShowing = false
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self:ClearPageButtonBind()
  self:CloseAllItems()
  self:ClearPresentedItems()
  self.CurrentPage = 0
  if nil ~= self.BindRewardUpdate then
    self.ParentSubModule:UnRegisterClaimSignInActivityRewardUIDelegate(self.BindRewardUpdate)
    self.BindRewardUpdate = nil
  end
  if nil ~= self.ObtainItemsPopup and nil ~= self.ObtainItemsUIOpenBindID then
    self.ObtainItemsPopup:UnRegisterOnObtainItemsUIOpenDelegate(self.ObtainItemsUIOpenBindID)
  end
  self.ObtainItemsUIOpenBindID = nil
  self.ObtainItemsPopup = nil
  self.bWaitingObtainItemsUIOpen = false
  if self.BindItemWidgetsLoaded then
    self.SIASystem:UnRegisterItemWidgetsLoadedDelegate(self.BindItemWidgetsLoaded)
    self.BindItemWidgetsLoaded = nil
  end
  if self.BindItemWidgetReady then
    self.SIASystem:UnRegisterItemWidgetReadyDelegate(self.BindItemWidgetReady)
    self.BindItemWidgetReady = nil
  end
  if self.BindItemPageReady then
    self.SIASystem:UnRegisterItemPageReadyDelegate(self.BindItemPageReady)
    self.BindItemPageReady = nil
  end
  if self.BindItemQueueReset then
    self.SIASystem:UnRegisterItemQueueResetDelegate(self.BindItemQueueReset)
    self.BindItemQueueReset = nil
  end
  if self.RedDotWidgetRegisterId then
    self.RedDotWidgetCreateSystem:RequestDestroyIndependentRedDotWidget(self.RedDotWidgetRegisterId)
    self.RedDotWidgetRegisterId = nil
  end
end

function c_UMG_7Day_Sign_Item_1:OnShow()
  self.bIsShowing = true
  if not self.CoreTickHandle then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick)
  end
  _SP.Logger.Log("[SignInActivityDebug] ItemGroup OnShow WidgetName:%s ControllerID:%s ActivityID:%s", tostring(self.WidgetName), tostring(self.ControllerID), tostring(self.SIASystem:GetActivityID()))
  self.bItemsClosed = false
  self.DisplayGeneration = self.SIASystem:GetItemQueueGeneration()
  self.SIASystem:SetItemDisplayActive(true)
  if not self.BindItemQueueReset then
    self.BindItemQueueReset = self.SIASystem:RegisterItemQueueResetDelegate(self, self.OnItemQueueReset)
  end
  if not self.BindItemWidgetReady then
    self.BindItemWidgetReady = self.SIASystem:RegisterItemWidgetReadyDelegate(self, self.OnItemWidgetReady)
  end
  if not self.BindItemPageReady then
    self.BindItemPageReady = self.SIASystem:RegisterItemPageReadyDelegate(self, self.OnItemPageReady)
  end
  self.bHandledFirstPageClaimedAutoScroll = false
  self.LastPageButtonToStart = nil
  self.WidgetBP.RedDot_Right:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:BindPageButton()
  self:ResetItemAnimTimer()
  self:UpdateItem()
end

function c_UMG_7Day_Sign_Item_1:OnHidden()
  _SP.Logger.Log("[SignInActivityDebug] ItemGroup OnHidden WidgetName:%s ControllerID:%s ActivityID:%s", tostring(self.WidgetName), tostring(self.ControllerID), tostring(self.SIASystem:GetActivityID()))
  self.bIsShowing = false
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self.SIASystem:SetItemDisplayActive(false)
  if self.BindItemWidgetReady then
    self.SIASystem:UnRegisterItemWidgetReadyDelegate(self.BindItemWidgetReady)
    self.BindItemWidgetReady = nil
  end
  if self.BindItemPageReady then
    self.SIASystem:UnRegisterItemPageReadyDelegate(self.BindItemPageReady)
    self.BindItemPageReady = nil
  end
  if self.BindItemQueueReset then
    self.SIASystem:UnRegisterItemQueueResetDelegate(self.BindItemQueueReset)
    self.BindItemQueueReset = nil
  end
  self.LastPageButtonToStart = nil
  self:ClearPageButtonBind()
  self:ClearPresentedItems()
end

function c_UMG_7Day_Sign_Item_1:OnCoreTick(DeltaTime)
  for k, v in pairs(self.ItemAnimTimer) do
    v:TickEvent(DeltaTime)
  end
  self:AttachReadyItems()
end

function c_UMG_7Day_Sign_Item_1:ClearPresentedItems()
  self:ResetItemAnimTimer()
  for Index, Handle in pairs(self.ImgTable) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(Handle)
    self.ImgTable[Index] = nil
  end
  for Index, BindID in pairs(self.RewardTipsBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
    self.RewardTipsBind[Index] = nil
  end
  for Index, BindID in pairs(self.RewardClickBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
    self.RewardClickBind[Index] = nil
  end
  if self.RedDotUIModule then
    for Index, Handle in pairs(self.RewardRedDotHandles) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(Handle)
      self.RewardRedDotHandles[Index] = nil
    end
  end
  if self:IsWidgetBPValid() then
    for Index = 1, self.ActivityNum do
      local Slot = self.WidgetBP["Slot_" .. Index]
      if Slot then
        Slot:ClearChildren()
      end
    end
  end
  self.BindControllerID = {}
  self.ItemTable = {}
end

function c_UMG_7Day_Sign_Item_1:OnItemQueueReset()
  self:CloseAllItems()
  self:ClearPresentedItems()
  self.DisplayGeneration = self.SIASystem:GetItemQueueGeneration()
  self.bItemsClosed = false
end

function c_UMG_7Day_Sign_Item_1:OnItemWidgetReady(Index, Generation)
  if self.bIsShowing and self.DisplayGeneration == Generation then
    self:UpdateRightPageRedDot()
  end
end

function c_UMG_7Day_Sign_Item_1:OnItemPageReady(Page, Generation)
  if self.bIsShowing and self.DisplayGeneration == Generation and self.WidgetBP.ItemList and self.WidgetBP.ItemList:GetCurrentPage() == Page then
    self:UpdateNavigationDefaultFocus()
  end
end

function c_UMG_7Day_Sign_Item_1:ResetItemAnimTimer()
  for _, Timer in pairs(self.ItemAnimTimer) do
    Timer:UnBind()
  end
  self.ItemAnimTimer = {}
end

function c_UMG_7Day_Sign_Item_1:BindPageButton()
  if not self:IsWidgetBPValid() then
    return
  end
  if not (self.WidgetBP.Btn_Page_Left and self.WidgetBP.Btn_Page_Right) or not self.WidgetBP.ItemList then
    return
  end
  if self.PageButtonBind.Left == nil then
    self.PageButtonBind.Left = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Page_Left.Btn_ClickArea.OnClicked, self, self.OnClickPage, true)
  end
  if nil == self.PageButtonBind.Right then
    self.PageButtonBind.Right = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Page_Right.Btn_ClickArea.OnClicked, self, self.OnClickPage, false)
  end
  if nil == self.PageButtonBind.PageChanged and self.WidgetBP.ItemList.BP_OnPageChanged then
    self.PageButtonBind.PageChanged = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.ItemList.BP_OnPageChanged, self, self.UpdatePageButtonVisibility, true)
  end
  self:UpdatePageButtonVisibility()
end

function c_UMG_7Day_Sign_Item_1:ClearPageButtonBind()
  for k, BindID in pairs(self.PageButtonBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
    self.PageButtonBind[k] = nil
  end
end

function c_UMG_7Day_Sign_Item_1:OnClickPage(_DelegateID, bToStart)
  local bWidgetValid = self:IsWidgetBPValid()
  local bHasItemList = bWidgetValid and self.WidgetBP.ItemList ~= nil
  if not bWidgetValid or not bHasItemList then
    return
  end
  if self.LastPageButtonToStart == bToStart then
    return
  end
  self.bHandledFirstPageClaimedAutoScroll = true
  local PageCount = self.WidgetBP.ItemList:GetPageCount()
  if PageCount <= 0 then
    return
  end
  self.LastPageButtonToStart = bToStart
  local TargetPageIndex = bToStart and FIRST_PAGE_INDEX or PageCount - 1
  self.WidgetBP.ItemList:TurnToPage(TargetPageIndex)
end

function c_UMG_7Day_Sign_Item_1:UpdatePageButtonVisibility(_DelegateID, bPageChanged)
  if not (self:IsWidgetBPValid() and self.WidgetBP.Btn_Page_Left and self.WidgetBP.Btn_Page_Right) or not self.WidgetBP.ItemList then
    return
  end
  local PageCount = self.WidgetBP.ItemList:GetPageCount()
  local NewPage = self.WidgetBP.ItemList:GetCurrentPage()
  local bCanPage = PageCount > 1
  local LeftVisibility = bCanPage and NewPage > FIRST_PAGE_INDEX and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed
  local RightVisibility = bCanPage and NewPage < PageCount - 1 and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed
  local LeftTips = _SP.MultiLanguageManager:GetLanguageTransData(1000001007)
  local RightTips = _SP.MultiLanguageManager:GetLanguageTransData(1000001008)
  local BtnPageLeft = self.WidgetBP.Btn_Page_Left
  local BtnPageRight = self.WidgetBP.Btn_Page_Right
  BtnPageLeft:SetVisibility(LeftVisibility)
  BtnPageRight:SetVisibility(RightVisibility)
  BtnPageLeft.Key_Console.Txt_Key:SetText(LeftTips)
  BtnPageRight.Key_Console.Txt_Key:SetText(RightTips)
  self.LastPageButtonToStart = NewPage == FIRST_PAGE_INDEX
  self.SIASystem:PrioritizeItemPage(NewPage)
  self:UpdateNavigationDefaultFocus()
  self:_UpdatePageChanged(bPageChanged, NewPage)
end

function c_UMG_7Day_Sign_Item_1:ResetItemHoverState()
  for _, ControllerID in pairs(self.ItemTable) do
    local ItemBP = self.ViewModel:GetWidgetBlueprintObjectByID(ControllerID)
    if ItemBP and ItemBP:IsValid() and ItemBP.Box_Hover then
      ItemBP.Box_Hover:SetRenderOpacity(0)
    end
  end
end

function c_UMG_7Day_Sign_Item_1:UpdateNavigationDefaultFocus()
  if _SP.GameSettingSystem:GetCurrentInputDevice() == UE.EHardwareDevicePrimaryType.Touch then
    return
  end
  if not self:IsWidgetBPValid() or not self.WidgetBP.ItemList then
    return
  end
  local ActivityUIData = self.SIASystem:GetCurrentSignInActivityUIData()
  local RewardInfoList = ActivityUIData and ActivityUIData.RewardInfoList
  local FocusIndex = 1
  if nil ~= RewardInfoList then
    local TomorrowAvailableIndex, LastClaimedIndex
    local bFoundCanClaim = false
    local ActivityNum = self.ActivityNum > 0 and self.ActivityNum or self.SIASystem:GetActivityNum()
    for i = 1, ActivityNum do
      local RewardInfo = RewardInfoList[i]
      if nil ~= RewardInfo then
        if RewardInfo.CanClaim then
          FocusIndex = i
          bFoundCanClaim = true
          break
        end
        if nil == TomorrowAvailableIndex and RewardInfo.TomorrowAvailable then
          TomorrowAvailableIndex = i
        end
        if RewardInfo.HasClaimed then
          LastClaimedIndex = i
        end
      end
    end
    if not bFoundCanClaim then
      FocusIndex = TomorrowAvailableIndex or LastClaimedIndex or 1
    end
  end
  local CurrentPage = self.WidgetBP.ItemList:GetCurrentPage()
  if CurrentPage < 0 then
    return
  end
  local FocusWantedPage = math.floor((FocusIndex - 1) / FIRST_PAGE_REWARD_COUNT)
  if FocusWantedPage ~= CurrentPage then
    FocusIndex = CurrentPage * FIRST_PAGE_REWARD_COUNT + 1
  end
  if not self.ItemTable[FocusIndex] then
    for Index = CurrentPage * FIRST_PAGE_REWARD_COUNT + 1, math.min((CurrentPage + 1) * FIRST_PAGE_REWARD_COUNT, self.ActivityNum) do
      if self.ItemTable[Index] then
        FocusIndex = Index
        break
      end
    end
  end
  local TargetWidget = self.ItemTable[FocusIndex] and self.WidgetBP["Slot_" .. FocusIndex]
  if TargetWidget and TargetWidget:HasAnyChildren() then
    _SP.UIManager:SetCurrentNavigationChild(self.WidgetBP, TargetWidget, true)
  end
end

function c_UMG_7Day_Sign_Item_1:_UpdatePageChanged(bPageChanged, NewPage)
  if not bPageChanged then
    return
  end
  if self.CurrentPage == NewPage then
    return
  end
  self.CurrentPage = NewPage
  self:ResetItemAnimTimer()
  for _, ControllerID in pairs(self.ItemTable) do
    local ItemBP = self.ViewModel:GetWidgetBlueprintObjectByID(ControllerID)
    if ItemBP and ItemBP:IsValid() then
      ItemBP:SetVisibility(UE.ESlateVisibility.Visible)
    end
  end
  self.SIASystem:PrioritizeItemPage(NewPage)
  self:ResetItemHoverState()
  if NewPage > FIRST_PAGE_INDEX then
    self:_MarkFirstPageTurnRead()
    self.WidgetBP.RedDot_Right:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.SIASystem:NotifyActivityPageChanged(false)
  else
    self.SIASystem:NotifyActivityPageChanged(true)
  end
  self:UpdateRightPageRedDot()
end

function c_UMG_7Day_Sign_Item_1:_MarkFirstPageTurnRead()
  if not self.bIsShowing then
    return
  end
  local SignInActivityModule = self:GetOtherSubModule("SignInActivity")
  if SignInActivityModule then
    SignInActivityModule:MarkFirstPageTurnRead(self.SIASystem:GetActivityID())
  end
end

function c_UMG_7Day_Sign_Item_1:TryAutoScrollToSecondPageOnFirstPageClaimed()
  if not self:IsWidgetBPValid() or not self.WidgetBP.ItemList then
    return false
  end
  local ActivityUIData = self.SIASystem:GetCurrentSignInActivityUIData()
  local RewardInfoList = ActivityUIData and ActivityUIData.RewardInfoList
  if self.ActivityNum <= FIRST_PAGE_REWARD_COUNT or nil == RewardInfoList then
    self.bHandledFirstPageClaimedAutoScroll = false
    return false
  end
  for Day = 1, FIRST_PAGE_REWARD_COUNT do
    local RewardInfo = RewardInfoList[Day]
    if nil == RewardInfo or RewardInfo.HasClaimed ~= true then
      self.bHandledFirstPageClaimedAutoScroll = false
      return false
    end
  end
  if self.bHandledFirstPageClaimedAutoScroll then
    return false
  end
  local PageCount = self.WidgetBP.ItemList:GetPageCount()
  if PageCount <= SECOND_PAGE_INDEX then
    return false
  end
  self.WidgetBP.RedDot_Right:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.bHandledFirstPageClaimedAutoScroll = true
  self.WidgetBP.ItemList:SetInitPage(SECOND_PAGE_INDEX)
  if self.WidgetBP.ItemList:GetCurrentPage() ~= SECOND_PAGE_INDEX then
    self.bHandledFirstPageClaimedAutoScroll = false
    self:UpdateRightPageRedDot()
    return false
  end
  self:_MarkFirstPageTurnRead()
  self.LastPageButtonToStart = false
  self:UpdatePageButtonVisibility(nil, true)
  return true
end

function c_UMG_7Day_Sign_Item_1:IsWidgetBPValid()
  return self.WidgetBP ~= nil and self.WidgetBP:IsValid()
end

function c_UMG_7Day_Sign_Item_1:CloseAllItems()
  if self.bItemsClosed then
    return
  end
  if not self.ViewModel then
    return
  end
  local CloseControllerIDTable = {}
  local ActivityNum = self.SIASystem:GetActivityNum()
  for i = 1, ActivityNum do
    local ControllerID = self.SIASystem:GetItemControllerID(i)
    if ControllerID then
      CloseControllerIDTable[ControllerID] = true
    end
  end
  for _, ControllerID in pairs(self.ItemTable) do
    if ControllerID then
      CloseControllerIDTable[ControllerID] = true
    end
  end
  for ControllerID, _ in pairs(CloseControllerIDTable) do
    self.ViewModel:CloseWidgetByID(ControllerID)
  end
  self.bItemsClosed = true
end

function c_UMG_7Day_Sign_Item_1:UpdateItem()
  if not self.bIsShowing or not self:IsWidgetBPValid() then
    return
  end
  self.ActivityNum = self.SIASystem:GetActivityNum()
  if self.ActivityNum <= 0 then
    return
  end
  self:TryAutoScrollToSecondPageOnFirstPageClaimed()
  self.SIASystem:LoadItemWidgets()
  self.DisplayGeneration = self.SIASystem:GetItemQueueGeneration()
  local CurrentPage = self.WidgetBP.ItemList and self.WidgetBP.ItemList:GetCurrentPage() or FIRST_PAGE_INDEX
  self.SIASystem:PrioritizeItemPage(CurrentPage)
  self:UpdateItemDisplay()
  self:UpdateRightPageRedDot()
end

function c_UMG_7Day_Sign_Item_1:OnItemWidgetsLoaded()
  if self.BindItemWidgetsLoaded then
    self.SIASystem:UnRegisterItemWidgetsLoadedDelegate(self.BindItemWidgetsLoaded)
    self.BindItemWidgetsLoaded = nil
  end
  if not self.bIsShowing or not self:IsWidgetBPValid() then
    return
  end
  self:UpdateItemDisplay()
end

function c_UMG_7Day_Sign_Item_1:IsAllItemsAttached()
  if self.ActivityNum <= 0 or not self:IsWidgetBPValid() then
    return false
  end
  for i = 1, self.ActivityNum do
    local ControllerID = self.SIASystem:GetItemControllerID(i)
    if nil == ControllerID or self.ItemTable[i] ~= ControllerID then
      return false
    end
    local Slot = self.WidgetBP["Slot_" .. i]
    if not Slot or not Slot:HasAnyChildren() then
      return false
    end
    local ItemBP = self.ViewModel:GetWidgetBlueprintObjectByID(ControllerID)
    if not ItemBP or not ItemBP:IsValid() then
      return false
    end
    if ItemBP:GetParent() ~= Slot then
      return false
    end
  end
  return true
end

function c_UMG_7Day_Sign_Item_1:AttachReadyItems()
  if not (self.bIsShowing and self:IsWidgetBPValid()) or self.DisplayGeneration ~= self.SIASystem:GetItemQueueGeneration() then
    return
  end
  local ItemList = self.WidgetBP.ItemList
  local CurrentPage = ItemList and ItemList:GetCurrentPage() or FIRST_PAGE_INDEX
  local PageCount = ItemList and math.min(ItemList:GetPageCount(), SECOND_PAGE_INDEX + 1) or 1
  if PageCount <= 0 or CurrentPage < FIRST_PAGE_INDEX or CurrentPage >= PageCount then
    return
  end
  local bCurrentPageAttached = false
  for Offset = 0, PageCount - 1 do
    local Page = (CurrentPage + Offset) % PageCount
    for Index = Page * FIRST_PAGE_REWARD_COUNT + 1, math.min((Page + 1) * FIRST_PAGE_REWARD_COUNT, self.ActivityNum) do
      if not (self.bIsShowing and self:IsWidgetBPValid()) or self.DisplayGeneration ~= self.SIASystem:GetItemQueueGeneration() or (ItemList and ItemList:GetCurrentPage() or FIRST_PAGE_INDEX) ~= CurrentPage then
        return
      end
      local ControllerID = self.SIASystem:GetItemControllerID(Index)
      if ControllerID and self.ItemTable[Index] ~= ControllerID and self.SIASystem:IsItemReadyForAttach(Index) then
        local Slot = self.WidgetBP["Slot_" .. Index]
        local ItemBP = self.ViewModel:GetWidgetBlueprintObjectByID(ControllerID)
        if Slot and ItemBP and ItemBP:IsValid() then
          Slot:ClearChildren()
          _SP.UIUtil.AddChildToPanel(Slot, self.WidgetBP, self.ControllerID, ItemBP, ControllerID)
          self.ItemTable[Index] = ControllerID
          self:SetItemData(Index)
          if not (self.bIsShowing and self:IsWidgetBPValid()) or self.DisplayGeneration ~= self.SIASystem:GetItemQueueGeneration() then
            return
          end
          if Page == CurrentPage then
            ItemBP:SetVisibility(UE.ESlateVisibility.Hidden)
            self:StartItemAnim(Index, Page)
            bCurrentPageAttached = true
          else
            ItemBP:SetVisibility(UE.ESlateVisibility.Visible)
          end
        end
      end
    end
  end
  if bCurrentPageAttached and self.bIsShowing and self:IsWidgetBPValid() and self.DisplayGeneration == self.SIASystem:GetItemQueueGeneration() then
    self:UpdateNavigationDefaultFocus()
  end
end

function c_UMG_7Day_Sign_Item_1:StartItemAnim(Index, Page)
  local Timer = self.ItemAnimTimer[Index]
  if Timer then
    Timer:UnBind()
  end
  Timer = _SP.DeclarationUtil.LuaTimerEvent()
  self.ItemAnimTimer[Index] = Timer
  Timer:Bind(self, self.ShowItemAnim, Index)
  Timer:Start(false, self.ItemAnimTime + 0.1 * (Index - Page * FIRST_PAGE_REWARD_COUNT))
end

function c_UMG_7Day_Sign_Item_1:UpdateRightPageRedDot()
  if not self:IsWidgetBPValid() then
    return
  end
  local CurrentPage = self.WidgetBP.ItemList and self.WidgetBP.ItemList:GetCurrentPage() or FIRST_PAGE_INDEX
  if self.ActivityNum <= FIRST_PAGE_REWARD_COUNT or CurrentPage > FIRST_PAGE_INDEX then
    self.WidgetBP.RedDot_Right:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local SignInActivityModule = self:GetOtherSubModule("SignInActivity")
  if SignInActivityModule and SignInActivityModule:HasFirstPageTurnRedDot(self.SIASystem:GetActivityID()) then
    self.WidgetBP.RedDot_Right:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    return
  end
  for Index = FIRST_PAGE_REWARD_COUNT + 1, self.ActivityNum do
    local RewardInfo = self.SIASystem:GetRewardData(Index)
    if RewardInfo and RewardInfo.CanClaim then
      self.WidgetBP.RedDot_Right:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      return
    end
  end
  self.WidgetBP.RedDot_Right:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_7Day_Sign_Item_1:SetItemData(Index)
  local ControllerID = self.ItemTable[Index]
  if nil == ControllerID then
    return
  end
  local ItemBP = self.ViewModel:GetWidgetBlueprintObjectByID(ControllerID)
  local ItemData = self.SIASystem:GetRewardData(Index)
  if nil == ItemData or nil == ItemBP then
    return
  end
  local Vis_Tomorrow = ItemData.TomorrowAvailable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local Vis_Get = ItemData.HasClaimed and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local Vis_CanClaim = ItemData.CanClaim and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local Vis_bJackpot = ItemData.bJackPot and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local Reward = ItemData.RewardItems[1]
  ItemBP.PanelTomorrow:SetVisibility(Vis_Tomorrow)
  ItemBP.Panel_Get:SetVisibility(Vis_Get)
  ItemBP.Overlay_CanClaim:SetVisibility(Vis_CanClaim)
  ItemBP.Img_BG_Noble:SetVisibility(Vis_CanClaim)
  ItemBP.Panel_Prompt:SetVisibility(Vis_CanClaim)
  ItemBP.Img_Nor_BGDeco_1:SetVisibility(Vis_bJackpot)
  ItemBP.SPTex_Item_Number:SetText(string.format("%02d", Index))
  ItemBP.SPTex_Tomorrow:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ItemData.TomorrowAvailableText))
  ItemBP.Text_Available:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ItemData.StateText))
  ItemBP.Text_NotAvailable:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ItemData.StateText))
  if ItemData.CanClaim then
    ItemBP.NS_UIFX_Triangle:ActivateSystem(true)
  else
    ItemBP.NS_UIFX_Triangle:DeactivateSystem()
  end
  if nil ~= self.RewardTipsBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardTipsBind[Index])
    self.RewardTipsBind[Index] = nil
  end
  if nil ~= self.ImgTable[Index] then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.ImgTable[Index])
    self.ImgTable[Index] = nil
  end
  self.ImgTable[Index] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(ControllerID, ItemBP.UMG_Common_Item_Small, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, Reward.ItemID, Reward.ItemCount > 1 and tostring(Reward.ItemCount) or nil, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, false)
  self.RewardTipsBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemBP.UMG_Common_Item_Small.ButtonClickedEvent, self, self.ClickRewardItem, Index)
  if self.BindControllerID[Index] ~= ControllerID then
    if nil ~= self.RewardClickBind[Index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardClickBind[Index])
      self.RewardClickBind[Index] = nil
    end
    self.BindControllerID[Index] = ControllerID
  end
  if nil == self.RewardClickBind[Index] then
    self.RewardClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemBP.Btn_ClickArea.OnClicked, self, self.ClickRewardItem, Index)
  end
  if self.RedDotUIModule then
    local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
    if self.RewardRedDotHandles[Index] then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RewardRedDotHandles[Index])
      self.RewardRedDotHandles[Index] = nil
    end
    self.RewardRedDotHandles[Index] = self.RedDotUIModule:RegisterRedDotWidget(RedDotClientConfigType.ActivitySignIn_Reward_Claimable, ItemBP.UMG_Common_RedDot, Index)
  end
end

function c_UMG_7Day_Sign_Item_1:ClickRewardItem(DelegateID, Index)
  local CurrentPage = -1
  if self:IsWidgetBPValid() and self.WidgetBP.ItemList then
    CurrentPage = self.WidgetBP.ItemList:GetCurrentPage()
  end
  local ClickSource = "Unknown"
  if self.RewardTipsBind[Index] == DelegateID then
    ClickSource = "RewardTips"
  elseif self.RewardClickBind[Index] == DelegateID then
    ClickSource = "ClickArea"
  end
  _SP.Logger.Log("[SignInActivityDebug] ClickRewardItem Source:%s DelegateID:%s Index:%s ControllerID:%s CurrentPage:%s WaitingObtain:%s", ClickSource, tostring(DelegateID), tostring(Index), tostring(self.ItemTable[Index]), tostring(CurrentPage), tostring(self.bWaitingObtainItemsUIOpen))
  self:ResetItemHoverState()
  if self.bWaitingObtainItemsUIOpen then
    return
  end
  if self.SIASystem and self.SIASystem.ReportTrackDayRewardClick then
    self.SIASystem:ReportTrackDayRewardClick(Index)
  end
  local ActivityUIData = self.SIASystem:GetCurrentSignInActivityUIData()
  if nil == ActivityUIData then
    return
  end
  local RewardInfoList = ActivityUIData.RewardInfoList
  local RewardInfo = RewardInfoList[Index]
  if nil == RewardInfo then
    return
  end
  if not RewardInfo.CanClaim then
    local Popup = self:GetOtherSubModule("Popup")
    if not Popup then
      _SP.Logger.LogWarn("c_UMG_7DaySign_Main : Popup is nil")
      return
    end
    if self.SIASystem and self.SIASystem.ReportTrackRewardPreviewClick then
      self.SIASystem:ReportTrackRewardPreviewClick(Index)
    end
    local ItemIDList = {}
    local CurClickIndex = 1
    local ActivityNum = self.ActivityNum > 0 and self.ActivityNum or self.SIASystem:GetActivityNum()
    for i = 1, ActivityNum do
      local RewardItems = RewardInfoList[i] and RewardInfoList[i].RewardItems
      for j = 1, RewardItems and #RewardItems or 0 do
        local ItemInfo = RewardItems[j]
        ItemIDList[#ItemIDList + 1] = ItemInfo.ItemID
        if i == Index and 1 == j then
          CurClickIndex = #ItemIDList
        end
      end
    end
    Popup:OnShowPropsTips({ItemListIds = ItemIDList, CurClickIndex = CurClickIndex})
  else
    self.SIASystem:RequestClaimSignInActivityReward(Index)
  end
end

function c_UMG_7Day_Sign_Item_1:OnClaimSignInActivityReward()
  self.bWaitingObtainItemsUIOpen = true
  self:UpdateItemDisplay()
end

function c_UMG_7Day_Sign_Item_1:OnObtainItemsUIOpen()
  self.bWaitingObtainItemsUIOpen = false
end

function c_UMG_7Day_Sign_Item_1:UpdateItemDisplay()
  for k, v in pairs(self.ItemTable) do
    self:SetItemData(k)
  end
  if not self:TryAutoScrollToSecondPageOnFirstPageClaimed() then
    self:UpdatePageButtonVisibility()
  end
  self:UpdateNavigationDefaultFocus()
  self:UpdateRightPageRedDot()
end

function c_UMG_7Day_Sign_Item_1:PlayItemAnim(StartIndex, EndIndex, bResetVisibility)
  StartIndex = StartIndex or 1
  EndIndex = EndIndex or self.ActivityNum
  self:ResetItemAnimTimer()
  local AnimOrder = 1
  for i = StartIndex, EndIndex do
    if bResetVisibility and self.ItemTable[i] ~= nil then
      local ItemBP = self.ViewModel:GetWidgetBlueprintObjectByID(self.ItemTable[i])
      if ItemBP and ItemBP:IsValid() then
        ItemBP:SetVisibility(UE.ESlateVisibility.Hidden)
      end
    end
    self.ItemAnimTimer[i] = _SP.DeclarationUtil.LuaTimerEvent()
    self.ItemAnimTimer[i]:Bind(self, self.ShowItemAnim, i)
    self.ItemAnimTimer[i]:Start(false, self.ItemAnimTime + 0.1 * AnimOrder)
    AnimOrder = AnimOrder + 1
  end
end

function c_UMG_7Day_Sign_Item_1:ShowItemAnim(ItemIdx)
  if not self.bIsShowing then
    return
  end
  if self.ItemTable[ItemIdx] == nil then
    return
  end
  local ItemBP = self.ViewModel:GetWidgetBlueprintObjectByID(self.ItemTable[ItemIdx])
  if not ItemBP or not ItemBP:IsValid() then
    return
  end
  ItemBP:SetVisibility(UE.ESlateVisibility.Visible)
  if not self:TryAutoScrollToSecondPageOnFirstPageClaimed() then
    self:UpdatePageButtonVisibility()
  end
  self:PlayUserWidgetAnimation({
    WidgetBP = ItemBP,
    AnimationName = "Common_In",
    bForcePlay = true
  })
end

function c_UMG_7Day_Sign_Item_1:SetItemAnimTime(Time)
  self.ItemAnimTime = Time
end

function c_UMG_7Day_Sign_Item_1:_ShowRightPageRedDot(CurrentRewardCount, TargetRewardCount)
  if TargetRewardCount < CurrentRewardCount then
    local ActivityUIData = self.SIASystem:GetCurrentSignInActivityUIData()
    local RewardInfoList = ActivityUIData and ActivityUIData.RewardInfoList
    local RewardInfo = RewardInfoList[CurrentRewardCount]
    if nil == RewardInfo or RewardInfo.CanClaim == true then
      self.WidgetBP.RedDot_Right:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

return c_UMG_7Day_Sign_Item_1
