local c_UMG_Balatro_BattlePass_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local LogTag = "[c_UMG_Balatro_BattlePass_Main]"

local function _ApplyLockedTag(itemWidget)
  if not itemWidget or not itemWidget.Slot_State then
    return
  end
  itemWidget.Slot_State:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  itemWidget.Slot_State:SetActiveByTag("Locked")
end

function c_UMG_Balatro_BattlePass_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_KnowledgeLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ProgressBar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Progress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self._BPSystem = self.ParentSubModule:GetSubModuleSystem("BattlePassSystem")
  if not self._BPSystem then
    _SP.Logger.LogWarn(LogTag .. " OnInitialize BattlePassSystem nil")
  end
  if self._BPSystem then
    self._DataBindID = self._BPSystem:RegisterDataUpdateDelegate(self, self.RefreshList)
  end
  if self.WidgetBP and self.WidgetBP.UniFallView_Reward then
    self.ViewInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Reward.BP_OnEntryInitialized, self, self.OnEntryInitialized)
    self.ViewReleaseHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Reward.BP_OnEntryReleased, self, self.OnEntryReleased)
  end
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.EntryBtnBind = {}
  self._BPDataCache = nil
end

function c_UMG_Balatro_BattlePass_Main:OnUnInitialize()
  if self.ViewInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ViewInitHandle)
    self.ViewInitHandle = nil
  end
  if self.ViewReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ViewReleaseHandle)
    self.ViewReleaseHandle = nil
  end
  for Index, _ in pairs(self.EntryBtnBind or {}) do
    self:_ClearBtnBind(Index)
  end
  self.EntryBtnBind = {}
  if self._BPSystem and self._DataBindID then
    self._BPSystem:UnregisterDataUpdateDelegate(self._DataBindID)
    self._DataBindID = nil
  end
  self._BPDataCache = nil
  self._BPSystem = nil
end

function c_UMG_Balatro_BattlePass_Main:UpdateBPData()
  if not self._BPSystem then
    return
  end
  self._BPDataCache = self._BPSystem:GetBPData()
  local data = self._BPDataCache
  if not data then
    return
  end
  self:SetWidgetLuaBindingValue("Text_Num_Text", tostring(data.NowLevel or 0))
  if data.bIsMaxLevel then
    self:SetWidgetLuaBindingValue("Text_Progress_Text", "MAX")
    self:SetWidgetLuaBindingValue("ProgressBar_Percent", 1)
  else
    local total = data.TotalExp and data.TotalExp > 0 and data.TotalExp or 1
    self:SetWidgetLuaBindingValue("Text_Progress_Text", string.format("%d/%d", data.NowExp or 0, data.TotalExp or 0))
    self:SetWidgetLuaBindingValue("ProgressBar_Percent", (data.NowExp or 0) / total)
  end
end

function c_UMG_Balatro_BattlePass_Main:OpenSelfWidget(Params)
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", locIDs.BattlePass_Title)
  if locIDs.BattlePass_KnowledgeLevel and locIDs.BattlePass_KnowledgeLevel > 0 then
    self:SetWidgetLuaBindingLocalizedText("Text_KnowledgeLevel_Text", locIDs.BattlePass_KnowledgeLevel)
  else
    self:SetWidgetLuaBindingValue("Text_KnowledgeLevel_Text", "")
  end
  self:UpdateBPData()
  if self.WidgetBP and self._BPDataCache then
    local rowsCount = #(self._BPDataCache.LevelRows or {})
    if rowsCount > 0 then
      if self.WidgetBP.UniFallView_Reward then
        self.WidgetBP.UniFallView_Reward:BP_SetListItems(rowsCount)
        self:_ApplyDefaultSelect()
      end
    else
      _SP.Logger.LogVerbose(LogTag .. " OpenSelfWidget LevelRows empty, skip BP_SetListItems")
    end
  end
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_Balatro_BattlePass_Main:_CalcDefaultSelectIndex()
  local data = self._BPDataCache
  if not (data and data.LevelRows) or 0 == #data.LevelRows then
    return 0
  end
  local NowLevel = data.NowLevel or 0
  local ClaimedLevel = data.ClaimedLevel or 0
  local firstClaimable, curLevelIdx
  for i, row in ipairs(data.LevelRows) do
    local Level = row.Level or i
    if not firstClaimable and ClaimedLevel < Level and NowLevel >= Level then
      firstClaimable = i - 1
    end
    if not curLevelIdx and Level == NowLevel then
      curLevelIdx = i - 1
    end
  end
  return firstClaimable or curLevelIdx or 0
end

function c_UMG_Balatro_BattlePass_Main:_ApplyDefaultSelect()
  if not (self.WidgetBP and self.WidgetBP.UniFallView_Reward) or not self._BPDataCache then
    return nil
  end
  local rowsCount = #(self._BPDataCache.LevelRows or {})
  if rowsCount <= 0 then
    return nil
  end
  local target = self:_CalcDefaultSelectIndex()
  local maxIndex = rowsCount - 1
  if target < 0 then
    target = 0
  end
  if maxIndex < target then
    target = maxIndex
  end
  self.WidgetBP.UniFallView_Reward:BP_ScrollItemIntoView(target)
  self.WidgetBP.UniFallView_Reward:BP_SetSelectedItem(target)
  return target
end

function c_UMG_Balatro_BattlePass_Main:OnShow()
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  self:SetWidgetLuaBindingLocalizedText("Top_WBP_Common_Title_Txt_Title_Text", locIDs.Subtitle)
  self:SetWidgetLuaBindingLocalizedText("Top_WBP_Common_Title_Txt_System_Text", locIDs.BattlePass_Title)
end

function c_UMG_Balatro_BattlePass_Main:OnHidden()
end

function c_UMG_Balatro_BattlePass_Main:BindEvent_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.Log(LogTag .. " BindEvent_Top_Btn_CloseGroup_Clicked \226\134\146 OpenEntry")
  local entranceSystem = self.ParentSubModule:GetSubModuleSystem("BalatroEntranceUI")
  if entranceSystem and entranceSystem.OpenEntry then
    entranceSystem:OpenEntry()
  else
    _SP.Logger.LogError(LogTag .. " BindEvent_Top_Btn_CloseGroup_Clicked: BalatroEntranceUI System missing")
  end
end

function c_UMG_Balatro_BattlePass_Main:RefreshList(UpdateParam)
  self:UpdateBPData()
  if self.WidgetBP and self._BPDataCache then
    local rowsCount = #(self._BPDataCache.LevelRows or {})
    if rowsCount > 0 and self.WidgetBP.UniFallView_Reward then
      self.WidgetBP.UniFallView_Reward:BP_SetListItems(rowsCount)
    end
  end
end

function c_UMG_Balatro_BattlePass_Main:OnEntryInitialized(DelegateID, Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn(LogTag .. " OnEntryInitialized Widget nil")
    return
  end
  local TblIndex = Index + 1
  local data = self._BPDataCache
  if not (data and data.LevelRows) or not data.LevelRows[TblIndex] then
    _SP.Logger.LogVerbose(LogTag .. " OnEntryInitialized LevelRows missing for index=" .. tostring(TblIndex))
    return
  end
  local levelRow = data.LevelRows[TblIndex]
  local NowLevel = data.NowLevel or 0
  local ClaimedLevel = data.ClaimedLevel or 0
  local Level = levelRow.Level or TblIndex
  local rewardItems = levelRow.RewardItems or {}
  local State
  if NowLevel < Level then
    State = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
  elseif ClaimedLevel >= Level then
    State = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received
  else
    State = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.WaitToReceive
  end
  local isLocked = NowLevel < Level
  local item1Widget = Widget.Item_Reward_1 or Widget.UMG_Common_Item
  local item2Widget = Widget.Item_Reward_2
  if rewardItems[1] and item1Widget then
    item1Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, item1Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, rewardItems[1].ItemID, rewardItems[1].Num, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
    _SP.UIManager.UIItemBPManager:SetItemSpecialState(item1Widget, State)
    if isLocked then
      _ApplyLockedTag(item1Widget)
    end
  elseif item1Widget then
    item1Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if item2Widget then
    if rewardItems[2] then
      item2Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, item2Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, rewardItems[2].ItemID, rewardItems[2].Num, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
      _SP.UIManager.UIItemBPManager:SetItemSpecialState(item2Widget, State)
      if isLocked then
        _ApplyLockedTag(item2Widget)
      end
    else
      item2Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  if Widget.Text_Num and Widget.Text_Num.SetText then
    Widget.Text_Num:SetText(tostring(Level))
  end
  if 1 == TblIndex then
    if Widget.SW_Dot_Start and Widget.SW_Dot_Start.SetVisibility then
      Widget.SW_Dot_Start:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if Widget.Text_Num_Start and Widget.Text_Num_Start.SetText then
      Widget.Text_Num_Start:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Text_Num_Start:SetText("0")
    end
  else
    if Widget.SW_Dot_Start and Widget.SW_Dot_Start.SetVisibility then
      Widget.SW_Dot_Start:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if Widget.Text_Num_Start and Widget.Text_Num_Start.SetVisibility then
      Widget.Text_Num_Start:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  if Widget.SW_Dot and Widget.SW_Dot.SetActiveWidgetIndex then
    if data.bIsMaxLevel or NowLevel >= Level then
      Widget.SW_Dot:SetActiveWidgetIndex(0)
    else
      Widget.SW_Dot:SetActiveWidgetIndex(1)
    end
  end
  if Widget.ProgressBar and Widget.ProgressBar.SetPercent then
    local Percent
    if data.bIsMaxLevel or NowLevel >= Level then
      Percent = 1
    elseif Level == NowLevel + 1 then
      local total = data.TotalExp and data.TotalExp > 0 and data.TotalExp or 1
      Percent = (data.NowExp or 0) / total
    else
      Percent = 0
    end
    Widget.ProgressBar:SetPercent(Percent)
  end
  self:_ClearBtnBind(TblIndex)
  self.EntryBtnBind[TblIndex] = self.EntryBtnBind[TblIndex] or {}
  local item1Btn = (not (item1Widget and item1Widget.Btn_ClickArea) or not item1Widget.Btn_ClickArea.OnClicked) and Widget.Btn_Reward and Widget.Btn_Reward.OnClicked
  if item1Btn then
    self.EntryBtnBind[TblIndex].OnClicked1 = _SP.DelegateEntry:RegisterMulticastCPPDelegate(item1Btn, self, self.OnEntryClicked, TblIndex, Widget, 1)
  end
  local item2Btn = item2Widget and item2Widget.Btn_ClickArea and item2Widget.Btn_ClickArea.OnClicked
  if item2Btn then
    self.EntryBtnBind[TblIndex].OnClicked2 = _SP.DelegateEntry:RegisterMulticastCPPDelegate(item2Btn, self, self.OnEntryClicked, TblIndex, Widget, 2)
  end
end

function c_UMG_Balatro_BattlePass_Main:OnEntryReleased(DelegateID)
  if not self.WidgetBP or not self.WidgetBP.UniFallView_Reward then
    return
  end
  local Num = self.WidgetBP.UniFallView_Reward:GetListItems()
  for i = 1, Num do
    local Widget = self.WidgetBP.UniFallView_Reward:GetEntryWidgetFromItem(i - 1)
    if not Widget then
      self:_ClearBtnBind(i)
    end
  end
  self.WidgetBP.UniFallView_Reward:BP_ClearSelection()
end

function c_UMG_Balatro_BattlePass_Main:_ClearBtnBind(Index)
  if self.EntryBtnBind and self.EntryBtnBind[Index] then
    if self.EntryBtnBind[Index].OnClicked1 then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EntryBtnBind[Index].OnClicked1)
    end
    if self.EntryBtnBind[Index].OnClicked2 then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EntryBtnBind[Index].OnClicked2)
    end
    self.EntryBtnBind[Index] = nil
  end
end

function c_UMG_Balatro_BattlePass_Main:OnEntryClicked(DelegateID, Index, Widget, ItemSlot)
  local data = self._BPDataCache
  if not (data and data.LevelRows) or not data.LevelRows[Index] then
    return
  end
  local levelRow = data.LevelRows[Index]
  local Level = levelRow.Level or Index
  local NowLevel = data.NowLevel or 0
  local ClaimedLevel = data.ClaimedLevel or 0
  if Level > NowLevel then
    self:_ShowItemTipsByList(levelRow.RewardItems, ItemSlot)
  elseif Level <= ClaimedLevel then
    self:_ShowItemTipsByList(levelRow.RewardItems, ItemSlot)
  elseif self._BPSystem then
    self._BPSystem:RequestReward(Level)
  end
end

function c_UMG_Balatro_BattlePass_Main:_ShowItemTipsByList(dataList, CurClickIndex)
  if not dataList or 0 == #dataList or not self.PopupModule then
    return
  end
  local PopupSystem = self.PopupModule:GetSubModuleSystem("PopupSystem")
  if not PopupSystem then
    _SP.Logger.LogWarn(LogTag .. " _ShowItemTipsByList PopupSystem nil")
    return
  end
  local ItemListIds = {}
  for _, v in ipairs(dataList) do
    ItemListIds[#ItemListIds + 1] = tonumber(v.ItemID)
  end
  local ClickIndex = CurClickIndex or 1
  if ClickIndex < 1 or ClickIndex > #ItemListIds then
    ClickIndex = 1
  end
  PopupSystem:OnShowPropsTips({ItemListIds = ItemListIds, CurClickIndex = ClickIndex}, "BalatroBattlePassUI")
end

function c_UMG_Balatro_BattlePass_Main:_BlockInput()
  if self.WidgetBP then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  end
end

function c_UMG_Balatro_BattlePass_Main:RestoreInput()
  if self.WidgetBP then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Balatro_BattlePass_Main:_PlayAnim(animName, onFinished)
  self:BeginTimerAnimationOperation()
  if self._currentAnim and self.WidgetBP and self.WidgetBP:IsAnimationPlaying(self._currentAnim) then
    if self._currentAnimName then
      self:StopUserWidgetAnimation(self.WidgetBP, self._currentAnimName)
    end
    self.WidgetBP:SetAnimationCurrentTime(self._currentAnim, self._currentAnim:GetEndTime())
    self._currentAnim = nil
    self._currentAnimName = nil
    self._currentAnimCallback = nil
  end
  local anim = self.WidgetBP and self.WidgetBP[animName] or nil
  if not anim then
    _SP.Logger.LogVerbose(LogTag .. " _PlayAnim animation missing: " .. tostring(animName))
    if onFinished then
      onFinished()
    end
    self:EndTimerAnimationOperation()
    return
  end
  self._currentAnim = anim
  self._currentAnimName = animName
  local request = {}
  self._currentAnimRequest = request
  self._currentAnimCallback = onFinished
  local args = {
    WidgetBP = self.WidgetBP,
    AnimationName = animName,
    AnimationParams = {
      StartAtTime = 0,
      NumLoopsToPlay = 1,
      PlayMode = 0,
      RestoreState = false
    }
  }
  args.LuaObject = self
  
  function args.Callback(controller)
    if controller._currentAnimRequest == request then
      controller._currentAnimRequest = nil
      controller._currentAnim = nil
      controller._currentAnimName = nil
      controller._currentAnimCallback = nil
    end
    if onFinished then
      onFinished()
    end
  end
  
  self:PlayUserWidgetAnimation_ReceiveEndByTimer(args)
  self:EndTimerAnimationOperation()
end

function c_UMG_Balatro_BattlePass_Main:OnSwitchIn()
  self:_BlockInput()
  self:_PlayAnim("SwichAnim_In")
end

function c_UMG_Balatro_BattlePass_Main:OnSwitchOut(onFinished)
  self:_BlockInput()
  self:_PlayAnim("SwichAnim_Out", onFinished)
end

function c_UMG_Balatro_BattlePass_Main:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self:_ApplyDefaultSelect()
  end
end

function c_UMG_Balatro_BattlePass_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

return c_UMG_Balatro_BattlePass_Main
