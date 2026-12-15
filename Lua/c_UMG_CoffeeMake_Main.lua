local c_UMG_CoffeeMake_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local AnimationDurationMap = {
  List_In = 0.25,
  List_Out = 0.33,
  Finish_Out = 1.58
}

function c_UMG_CoffeeMake_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_CoffeeMake_Time_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CoffeeMake_Time_Panel_AddTime_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_CoffeeMake_Time_Txt_AddTime_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CoffeeMake_Time_Pro_Time_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_CoffeeMake_Pro_List_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CoffeeMake_Pro_List_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_CoffeeMake_Pro_List_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  local CoffeeMakeModule = self:GetOtherSubModule("CoffeeMake")
  if not CoffeeMakeModule then
    _SP.Logger.LogWarn("c_UMG_CoffeeMake_Main:OnShow CoffeeMakeModule is nil")
    return
  end
  self.ProcessV2System = CoffeeMakeModule:GetCoffeeMakeProcessV2()
  if not self.ProcessV2System then
    _SP.Logger.LogWarn("c_UMG_CoffeeMake_Main:OnShow ProcessV2System is nil")
    return
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.ListTabInitHandle = nil
  self.ListTabReleasedHandle = nil
  self.OrderReqIconListHandles = {}
  self.DisplayedOrderIndexToID = {}
  self.DisplayList = {}
  self.NextEntryIndex = 0
  self.OrderAnimFSM = {}
  self.OrderDisplayCache = {}
  self.ProListInitHandle = nil
  self.ProListReleasedHandle = nil
  self.SelectedIconsByStepType = {}
  self.QTEStepTypeToIconPath = {
    [3] = self.ParentSubModule.SubModuleConfig.Btn_QTE_1_IconPath,
    [4] = self.ParentSubModule.SubModuleConfig.Btn_QTE_2_IconPath,
    [6] = self.ParentSubModule.SubModuleConfig.Btn_QTE_3_IconPath
  }
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.FSMClock = 0
  self.StageTimeMS = 180000
end

function c_UMG_CoffeeMake_Main:OnUnInitialize()
  self:_ClearAllBinds()
  self:_SetTickEnable(false)
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
  end
  self:_ClearEvents()
  self.ProListRefreshTimerHandle = nil
  self.TimeUpAnimTimer = nil
  self.AddTimeAnimTimer = nil
  self.bWarningLoopPlaying = false
  self.LastFeverState = false
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if self.BindIDMovieLoadFinish then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMovieLoadFinish)
    self.BindIDMovieLoadFinish = nil
  end
  self:StopMovie()
end

function c_UMG_CoffeeMake_Main:OnShow()
  if self.ProcessV2System and self.ProcessV2System.ProcessData then
    local StageData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CoffeeStage, self.ProcessV2System.ProcessData.StageID)
    if StageData then
      self.StageTimeMS = StageData.StageTime
    else
      _SP.Logger.LogFormat("[CoffeeMake]c_UMG_CoffeeMake_Main:OnInitialize StageData is nil, StageID=%q", self.ProcessV2System.ProcessData.StageID)
    end
  end
  self.FSMClock = 0
  self:_SetTickEnable(true)
  self.ListTabInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Tab.BP_OnEntryInitialized, self, self._OnListTabEntryInit)
  self.ListTabReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Tab.BP_OnEntryReleased, self, self._OnListTabEntryReleased)
  self.ProListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_CoffeeMake_Pro_List.List_Completion.BP_OnEntryInitialized, self, self._OnProListEntryInit)
  self.ProListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_CoffeeMake_Pro_List.List_Completion.BP_OnEntryReleased, self, self._OnProListEntryReleased)
  self:_RegisterEvents()
  self:_RebuildOrderList()
  self:_RefreshProList()
  if self.ProcessV2System then
    self.WidgetBP.UMG_CoffeeMake_Turnover.Txt_Turnover:SetCurText(tostring(self.ProcessV2System.ProcessData.Score))
  end
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.PlayingMoviePath = nil
  self.ActivePanelName = nil
  self.PendingPanelName = nil
  self.ClosePanelName = nil
  self.ClosePanelDelay = nil
  self.BindIDMovieLoadFinish_1 = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_BG_1.OnMovieLoadFinish, self, self._RealPlayMovie, 1)
  self.BindIDMovieLoadFinish_2 = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_BG_2.OnMovieLoadFinish, self, self._RealPlayMovie, 2)
end

function c_UMG_CoffeeMake_Main:OnHidden()
  self:_ClearAllBinds()
  self:_SetTickEnable(false)
  self:_ClearEvents()
  self.ProListRefreshTimerHandle = nil
  if self.bWarningLoopPlaying then
    self.bWarningLoopPlaying = nil
    self.WidgetBP.UMG_CoffeeMake_Time:StopAnimation(self.WidgetBP.UMG_CoffeeMake_Time.Warning_Loop)
  end
  if self.LastFeverState then
    self.LastFeverState = nil
    self.WidgetBP.UMG_CoffeeMake_Turnover:PlayAnimation(self.WidgetBP.UMG_CoffeeMake_Turnover.Combo_Out)
  end
  if self.BindIDMovieLoadFinish_1 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMovieLoadFinish_1)
    self.BindIDMovieLoadFinish_1 = nil
  end
  if self.BindIDMovieLoadFinish_2 then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMovieLoadFinish_2)
    self.BindIDMovieLoadFinish_2 = nil
  end
end

function c_UMG_CoffeeMake_Main:_ClearAllBinds()
  if self.ListTabInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListTabInitHandle)
    self.ListTabInitHandle = nil
  end
  if self.ListTabReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListTabReleasedHandle)
    self.ListTabReleasedHandle = nil
  end
  for OrderIndex, _ in pairs(self.OrderReqIconListHandles or {}) do
    self:_ClearOrderReqIconListHandles(OrderIndex)
  end
  self.OrderReqIconListHandles = {}
  self.DisplayedOrderIndexToID = {}
  self.DisplayList = {}
  self.NextEntryIndex = 0
  self.OrderAnimFSM = {}
  self.OrderDisplayCache = {}
  if self.ProListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ProListInitHandle)
    self.ProListInitHandle = nil
  end
  if self.ProListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ProListReleasedHandle)
    self.ProListReleasedHandle = nil
  end
  self.SelectedIconsByStepType = {}
end

function c_UMG_CoffeeMake_Main:_ClearOrderReqIconListHandles(OrderIndex)
  local Handles = self.OrderReqIconListHandles[OrderIndex]
  if not Handles then
    return
  end
  if Handles.InitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handles.InitHandle)
    Handles.InitHandle = nil
  end
  self.OrderReqIconListHandles[OrderIndex] = nil
end

function c_UMG_CoffeeMake_Main:_FSM_Enter(OrderID, state, animName)
  local now = self.FSMClock
  local duration = animName and (AnimationDurationMap[animName] or 0) or 0
  self.OrderAnimFSM[OrderID] = {
    state = state,
    animName = animName,
    animStartTime = now,
    expireTime = duration > 0 and now + duration or nil
  }
  _SP.Logger.LogFormat("[FSM] OrderID=%s -> %s anim=%s dur=%.2f", OrderID, state, tostring(animName), duration)
end

function c_UMG_CoffeeMake_Main:_FSM_StartExit(OrderID, animName)
  local s = self.OrderAnimFSM[OrderID]
  if s and s.state == "Out" then
    _SP.Logger.LogWarn("[FSM] \233\135\141\229\164\141\233\128\128\229\135\186\229\183\178\229\191\189\231\149\165 OrderID=" .. tostring(OrderID))
    return
  end
  self:_FSM_Enter(OrderID, "Out", animName)
  self:_PlayAnimOnCurrentEntry(OrderID, animName, 0)
end

function c_UMG_CoffeeMake_Main:_PlayAnimOnCurrentEntry(OrderID, animName, startTime)
  for Index, DisplayedOrderID in pairs(self.DisplayedOrderIndexToID) do
    if DisplayedOrderID == OrderID then
      local ItemWidget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(Index - 1)
      if ItemWidget then
        local Anim = ItemWidget[animName]
        if Anim then
          ItemWidget:PlayAnimation(Anim, startTime)
          _SP.Logger.LogFormat("[FSM] \230\146\173\230\148\190\229\138\168\231\148\187 OrderID=%s Index=%d Anim=%s start=%.2f", OrderID, Index, animName, startTime)
        else
          _SP.Logger.LogWarn("[FSM] anim not found: " .. tostring(animName))
        end
      end
      return
    end
  end
  _SP.Logger.LogWarn("[FSM] _PlayAnimOnCurrentEntry OrderID \228\184\141\229\156\168\230\152\190\231\164\186\229\136\151\232\161\168: " .. tostring(OrderID))
end

function c_UMG_CoffeeMake_Main:_FSM_Tick()
  if next(self.OrderAnimFSM) == nil then
    return
  end
  local now = self.FSMClock
  for OrderID, s in pairs(self.OrderAnimFSM) do
    if s.expireTime and now >= s.expireTime then
      if s.state == "In" then
        s.state = "Active"
        s.animName = nil
        s.expireTime = nil
      elseif s.state == "Out" then
        self.OrderAnimFSM[OrderID] = nil
        self.OrderDisplayCache[OrderID] = nil
        self:_RemoveOrderEntry(OrderID)
      end
    end
  end
end

function c_UMG_CoffeeMake_Main:_RebuildOrderList()
  if not self.ProcessV2System or not self.ProcessV2System.ProcessData then
    return
  end
  self.DisplayList = {}
  local Count = 0
  for _, Order in ipairs(self.ProcessV2System.ProcessData.ActiveOrderList or {}) do
    Count = Count + 1
    self.DisplayList[Count] = Order.ID
  end
  self.NextEntryIndex = Count
  self.WidgetBP.List_Tab:BP_SetListItems(Count)
  _SP.Logger.LogFormat("[CoffeeMake]_RebuildOrderList Count=%d FSMCount=%d", Count, _SP.SPUtil.CountTableNum(self.OrderAnimFSM))
end

function c_UMG_CoffeeMake_Main:_AppendOrderEntry(OrderID)
  for _, DisplayedOrderID in pairs(self.DisplayList) do
    if DisplayedOrderID == OrderID then
      _SP.Logger.LogWarn("[CoffeeMake]_AppendOrderEntry \232\174\162\229\141\149\229\183\178\229\156\168\230\152\190\231\164\186\229\136\151\232\161\168 OrderID=" .. tostring(OrderID))
      return
    end
  end
  if next(self.DisplayList) == nil then
    self.DisplayList[1] = OrderID
    self.NextEntryIndex = 1
    self.WidgetBP.List_Tab:BP_SetListItems(1)
  else
    local EntryIndex = self.NextEntryIndex
    self.NextEntryIndex = EntryIndex + 1
    self.DisplayList[EntryIndex + 1] = OrderID
    self.WidgetBP.List_Tab:AddItem()
  end
  _SP.Logger.LogFormat("[CoffeeMake]_AppendOrderEntry OrderID=%s NextEntryIndex=%d", OrderID, self.NextEntryIndex)
end

function c_UMG_CoffeeMake_Main:_RemoveOrderEntry(OrderID)
  for Index, DisplayedOrderID in pairs(self.DisplayList) do
    if DisplayedOrderID == OrderID then
      self.DisplayList[Index] = nil
      self.WidgetBP.List_Tab:RemoveItemByIndex(Index - 1)
      if nil == next(self.DisplayList) then
        self.NextEntryIndex = 0
        self.WidgetBP.List_Tab:BP_SetListItems(0)
      end
      _SP.Logger.LogFormat("[CoffeeMake]_RemoveOrderEntry OrderID=%s Index=%d", OrderID, Index - 1)
      return
    end
  end
end

function c_UMG_CoffeeMake_Main:_FindActiveOrderByID(OrderID)
  if not self.ProcessV2System or not self.ProcessV2System.ProcessData then
    return nil
  end
  for _, Order in ipairs(self.ProcessV2System.ProcessData.ActiveOrderList or {}) do
    if Order.ID == OrderID then
      return Order
    end
  end
  return nil
end

function c_UMG_CoffeeMake_Main:_BuildDisplayCache(OrderData)
  local IconPathList = {}
  local IngreData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CoffeeIngre, OrderData.IngreID)
  if IngreData and IngreData.IconPath and IngreData.IconPath ~= "" then
    table.insert(IconPathList, IngreData.IconPath)
  end
  if OrderData.Cup then
    local Key = string.format("CupSize_%d_IconPath", OrderData.Cup)
    local CupIconPath = self.ParentSubModule.SubModuleConfig[Key]
    if CupIconPath then
      table.insert(IconPathList, CupIconPath)
    end
  end
  if OrderData.AddInsList then
    for _, AddInsID in ipairs(OrderData.AddInsList) do
      local AddInsData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CoffeeAddIns, AddInsID)
      if AddInsData and AddInsData.IconPath and AddInsData.IconPath ~= "" then
        table.insert(IconPathList, AddInsData.IconPath)
      end
    end
  end
  return {
    Desc = _SP.MultiLanguageManager:GetLanguageTransData(OrderData.Desc),
    HeadIconPath = OrderData.HeadIcon,
    IconPathList = IconPathList
  }
end

function c_UMG_CoffeeMake_Main:_ApplyDisplayCache(Widget, cache, Index)
  if Widget.Text_Desc then
    Widget.Text_Desc:SetText(cache.Desc)
  end
  if cache.HeadIconPath and cache.HeadIconPath ~= "" then
    self.IconLoader:LoadIcon(cache.HeadIconPath, self, self._OnHeadIconLoaded, Index)
  end
  self:_InitOrderReqIconListFromCache(Widget, cache.IconPathList, Index)
end

function c_UMG_CoffeeMake_Main:_FillEntryContent(Widget, OrderID, Index)
  local Order = self:_FindActiveOrderByID(OrderID)
  if Order then
    local OrderData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CoffeeOrder, Order.OrderID)
    if not OrderData then
      _SP.Logger.LogCfgError("C_CoffeeOrder", Order.OrderID, nil, "_FillEntryContent OrderData nil, ConfigID=%s", tostring(Order.OrderID))
      return
    end
    local cache = self:_BuildDisplayCache(OrderData)
    self.OrderDisplayCache[OrderID] = cache
    self:_ApplyDisplayCache(Widget, cache, Index)
  else
    local cache = self.OrderDisplayCache[OrderID]
    if cache then
      self:_ApplyDisplayCache(Widget, cache, Index)
      _SP.Logger.LogFormat("_FillEntryContent \233\128\128\229\135\186\228\184\173\228\187\142\231\188\147\229\173\152\229\161\171 OrderID=%s", OrderID)
    else
      _SP.Logger.LogWarn("_FillEntryContent \230\149\176\230\141\174\229\177\130\229\146\140\231\188\147\229\173\152\233\131\189\230\178\161\230\156\137 OrderID=" .. tostring(OrderID))
    end
  end
end

function c_UMG_CoffeeMake_Main:_OnListTabEntryInit(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local OrderID = self.DisplayList[ItemIndex]
  local fsm = self.OrderAnimFSM[OrderID]
  _SP.Logger.LogFormat("[CoffeeMake][FSM] EntryInit Index=%d OrderID=%s state=%s", ItemIndex, tostring(OrderID), fsm and fsm.state or "nil")
  self.DisplayedOrderIndexToID[ItemIndex] = OrderID
  if not OrderID then
    return
  end
  if Widget.Finish_Out then
    Widget:StopAnimation(Widget.Finish_Out)
  end
  if Widget.List_Out then
    Widget:StopAnimation(Widget.List_Out)
  end
  self:_FillEntryContent(Widget, OrderID, Index)
  if not fsm or fsm.state == "Active" then
    if Widget.List_In then
      Widget:PlayAnimation(Widget.List_In, AnimationDurationMap.List_In)
    end
    return
  end
  local Anim = Widget[fsm.animName]
  if not Anim then
    return
  end
  local elapsed = self.FSMClock - fsm.animStartTime
  local duration = AnimationDurationMap[fsm.animName] or 0
  if duration > 0 and elapsed >= duration then
    Widget:PlayAnimation(Anim, duration)
  else
    Widget:PlayAnimation(Anim, math.max(0, elapsed))
  end
  _SP.Logger.LogFormat("[FSM] \231\187\173\230\146\173 OrderID=%s state=%s elapsed=%.2f", OrderID, fsm.state, elapsed)
end

function c_UMG_CoffeeMake_Main:_OnListTabEntryReleased(DelegateID, Index, Widget)
  local HeadWidget = Widget.UMG_CoffeeMake_Head
  local Material = HeadWidget.Img_Pro:GetDynamicMaterial()
  Material:SetScalarParameterValue("Percent", 1)
  HeadWidget.Img_Pro:SetColorAndOpacity(HeadWidget.ProgressBarColor[1])
  self:_ClearOrderReqIconListHandles(Index + 1)
  self.DisplayedOrderIndexToID[Index + 1] = nil
end

function c_UMG_CoffeeMake_Main:_OnHeadIconLoaded(Texture, Index)
  if not Texture then
    return
  end
  local ItemWidget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(Index)
  if not ItemWidget then
    return
  end
  ItemWidget.UMG_CoffeeMake_Head.Img_Hero:SetBrushFromTexture(Texture)
end

function c_UMG_CoffeeMake_Main:_InitOrderReqIconListFromCache(Widget, IconPathList, Index)
  local OrderIndex1Based = Index + 1
  if self.OrderReqIconListHandles[OrderIndex1Based] then
    self:_ClearOrderReqIconListHandles(OrderIndex1Based)
  end
  if not IconPathList or 0 == #IconPathList then
    return
  end
  local InitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.List_CoffeeMake.BP_OnEntryInitialized, self, self._OnOrderReqIconEntryInit, OrderIndex1Based)
  self.OrderReqIconListHandles[OrderIndex1Based] = {InitHandle = InitHandle, IconPathList = IconPathList}
  Widget.List_CoffeeMake:BP_SetListItems(#IconPathList)
end

function c_UMG_CoffeeMake_Main:_OnOrderReqIconEntryInit(DelegateID, InnerIndex, InnerWidget, OrderIndex)
  local Handles = self.OrderReqIconListHandles[OrderIndex]
  if not Handles or not Handles.IconPathList then
    return
  end
  local IconIndex = InnerIndex + 1
  local IconPath = Handles.IconPathList[IconIndex]
  if not IconPath or not InnerWidget.Img_icon then
    return
  end
  self.IconLoader:LoadIcon(IconPath, self, self._OnOrderReqIconLoaded, OrderIndex, IconIndex)
end

function c_UMG_CoffeeMake_Main:_OnOrderReqIconLoaded(Texture, OrderIndex, IconIndex)
  if not Texture then
    return
  end
  local ItemWidget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(OrderIndex - 1)
  if not ItemWidget or not ItemWidget.List_CoffeeMake then
    return
  end
  local InnerWidget = ItemWidget.List_CoffeeMake:GetEntryWidgetFromItem(IconIndex - 1)
  if InnerWidget and InnerWidget.Img_icon then
    InnerWidget.Img_icon:SetBrushFromTexture(Texture)
  end
end

function c_UMG_CoffeeMake_Main:_OnOrderAdded(Order)
  _SP.Logger.LogFormat("[CoffeeMake]_OnOrderAdded OrderID=%s ConfigID=%q", Order.ID, Order.OrderID)
  self:_FSM_Enter(Order.ID, "In", "List_In")
  self:_AppendOrderEntry(Order.ID)
end

function c_UMG_CoffeeMake_Main:_OnOrderTimeout(Order)
  _SP.Logger.LogFormat("[CoffeeMake]_OnOrderTimeout OrderID=%s ConfigID=%q", Order.ID, Order.OrderID)
  self:_FSM_StartExit(Order.ID, "List_Out")
end

function c_UMG_CoffeeMake_Main:_OnOrderMatched(Order, OrderScore)
  _SP.Logger.LogFormat("[CoffeeMake]_OnOrderMatched OrderID=%s ConfigID=%q Score=%s", Order.ID, Order.OrderID, OrderScore)
  self:_FSM_StartExit(Order.ID, "Finish_Out")
  self.WidgetBP.UMG_CoffeeMake_Pro_List:PlayAnimation(self.WidgetBP.UMG_CoffeeMake_Pro_List.Complete)
end

function c_UMG_CoffeeMake_Main:PlayAnimThenLateRefreshProList(StepType)
  _SP.Logger.LogFormat("[CoffeeMake]PlayAnimThenLateRefreshProList StepType=%s", StepType)
  local StepNum = self.ParentSubModule.SubModuleConfig.StepTypeToNum[StepType]
  if not StepNum then
    _SP.Logger.LogWarn("PlayAnimThenLateRefreshProList StepNum is nil, StepType=%s", tostring(StepType))
    return
  end
  local TargetIndex = (StepNum - 1) * 2
  local ItemWidget = self.WidgetBP.UMG_CoffeeMake_Pro_List.List_Completion:GetEntryWidgetFromItem(TargetIndex)
  if not ItemWidget then
    _SP.Logger.LogWarn("PlayAnimThenLateRefreshProList ItemWidget is nil, TargetIndex=" .. tostring(TargetIndex))
    return
  end
  if ItemWidget.Refresh then
    ItemWidget:PlayAnimation(ItemWidget.Refresh)
    _SP.Logger.LogFormat("PlayAnimThenLateRefreshProList Play Refresh, StepType=%s StepNum=%d TargetIndex=%d", StepType, StepNum, TargetIndex)
  else
    _SP.Logger.LogWarn("PlayAnimThenLateRefreshProList Refresh animation not found on ItemWidget")
  end
  if self:IsLastStep() then
    return
  end
  self.ProListRefreshTimerHandle = nil
  self.ProListRefreshTimerHandle = _SP.DeclarationUtil.LuaTimerEvent()
  self.ProListRefreshTimerHandle:Bind(self, self._RefreshProList)
  self.ProListRefreshTimerHandle:Start(false, 0.6)
end

function c_UMG_CoffeeMake_Main:_OnScoreChanged(TotalScore, IsFever)
  _SP.Logger.LogFormat("[CoffeeMake]_OnScoreChanged TotalScore=%s IsFever=%s", TotalScore, IsFever)
  if IsFever then
    self.WidgetBP.UMG_CoffeeMake_Turnover.Txt_Turnover:SetTargetText(tostring(TotalScore))
    self.WidgetBP.UMG_CoffeeMake_Turnover:PlayAnimation(self.WidgetBP.UMG_CoffeeMake_Turnover.Growth_Anim)
  else
    self.WidgetBP.UMG_CoffeeMake_Turnover.Txt_Turnover:SetCurText(tostring(TotalScore))
  end
end

function c_UMG_CoffeeMake_Main:_OnFeverStateChanged(IsFever)
  _SP.Logger.LogFormat("[CoffeeMake]_OnFeverStateChanged IsFever=%s", IsFever)
  if IsFever and not self.LastFeverState then
    self.WidgetBP.UMG_CoffeeMake_Turnover:PlayAnimation(self.WidgetBP.UMG_CoffeeMake_Turnover.Combo_In)
  elseif not IsFever and self.LastFeverState then
    self.WidgetBP.UMG_CoffeeMake_Turnover:PlayAnimation(self.WidgetBP.UMG_CoffeeMake_Turnover.Combo_Out)
  end
  self.LastFeverState = IsFever
end

function c_UMG_CoffeeMake_Main:_OnLeftTimeChanged(AddDurationMS)
  local AddTimeSec = math.ceil(AddDurationMS / 1000)
  if AddTimeSec > 0 then
    local AddTimeStr = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1890210258), AddTimeSec)
    self:SetWidgetLuaBindingValue("UMG_CoffeeMake_Time_Txt_AddTime_Text", AddTimeStr)
    self:SetWidgetLuaBindingValue("UMG_CoffeeMake_Time_Panel_AddTime_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:_PlayAddTimeInAnim()
  end
  _SP.Logger.LogFormat("[CoffeeMake]_OnLeftTimeChanged AddDurationMS=%s AddTimeSec=%s", AddDurationMS, AddTimeSec)
end

function c_UMG_CoffeeMake_Main:_SetTickEnable(bEnable)
  if bEnable and not self.TickHandle then
    _SP.Logger.Log("c_UMG_CoffeeMake_Main:_SetTickEnable Register")
    self.TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  elseif not bEnable and self.TickHandle then
    _SP.Logger.Log("c_UMG_CoffeeMake_Main:_SetTickEnable UnRegister")
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.TickHandle)
    self.TickHandle = nil
  end
end

function c_UMG_CoffeeMake_Main:OnCoreTick(DeltaTime)
  self.FSMClock = self.FSMClock + DeltaTime
  if self.ClosePanelName then
    self.ClosePanelDelay = self.ClosePanelDelay - DeltaTime
    if self.ClosePanelDelay <= 0 then
      self:_ClosePanel()
      if self.ActivePanelName and self.WidgetBP[self.ActivePanelName] then
        self.WidgetBP[self.ActivePanelName]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
      self.ClosePanelName = nil
    end
  end
  if not self.ProcessV2System then
    return
  end
  local ProcessData = self.ProcessV2System.ProcessData
  if not ProcessData then
    return
  end
  local TotalDurationMS = ProcessData.TotalDurationMS
  local ElapsedMS = ProcessData.ElapsedMS
  local RemainingMS = TotalDurationMS - ElapsedMS
  self:_UpdateTimeText(RemainingMS)
  self:_UpdateTimeProgress(RemainingMS, self.StageTimeMS)
  for Index, OrderID in pairs(self.DisplayedOrderIndexToID) do
    local ItemWidget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(Index - 1)
    if ItemWidget then
      local fsm = self.OrderAnimFSM[OrderID]
      if fsm and fsm.state == "Active" then
        local HeadWidget = ItemWidget.UMG_CoffeeMake_Head
        local Material = HeadWidget.Img_Pro:GetDynamicMaterial()
        local Order = self:_FindActiveOrderByID(OrderID)
        if Order and Order.OrderTimeMS and Order.OrderTimeMS > 0 then
          local Percent = Order.RemainingMS / Order.OrderTimeMS
          Material:SetScalarParameterValue("Percent", Percent)
          if Percent > 0.25 then
            HeadWidget.Img_Pro:SetColorAndOpacity(HeadWidget.ProgressBarColor[1])
          else
            HeadWidget.Img_Pro:SetColorAndOpacity(HeadWidget.ProgressBarColor[2])
          end
        end
      end
    end
  end
  if RemainingMS <= self.ParentSubModule.SubModuleConfig.CountDownRedTimeMS then
    self:_PlayWarningLoop(true)
  else
    self:_PlayWarningLoop(false)
  end
  self:_FSM_Tick()
  if self.AddTimeAnimTimer then
    self.AddTimeAnimTimer:TickEvent(DeltaTime)
  end
  if self.ProListRefreshTimerHandle then
    self.ProListRefreshTimerHandle:TickEvent(DeltaTime)
  end
  if self.TimeUpAnimTimer then
    self.TimeUpAnimTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_CoffeeMake_Main:_UpdateTimeText(RemainingMS)
  local Seconds = math.max(0, math.ceil(RemainingMS / 1000))
  local Minutes = math.floor(Seconds / 60)
  local Secs = Seconds % 60
  local TimeStr = string.format("%d:%02d", Minutes, Secs)
  self:SetWidgetLuaBindingValue("UMG_CoffeeMake_Time_Text_Num_Text", TimeStr)
end

function c_UMG_CoffeeMake_Main:_UpdateTimeProgress(RemainingMS, TotalDurationMS)
  local Progress = 0
  Progress = RemainingMS / TotalDurationMS
  Progress = math.max(0, math.min(1, Progress))
  self:SetWidgetLuaBindingValue("UMG_CoffeeMake_Time_Pro_Time_Percent", Progress)
end

function c_UMG_CoffeeMake_Main:_PlayAddTimeInAnim()
  self.AddTimeAnimTimer = nil
  self.WidgetBP.UMG_CoffeeMake_Time:PlayAnimation(self.WidgetBP.UMG_CoffeeMake_Time.AddTime_In)
  self.AddTimeAnimTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.AddTimeAnimTimer:Bind(self, self._OnAddTimeInAnimFinished)
  self.AddTimeAnimTimer:Start(false, 1.0)
  self:SetWidgetLuaBindingValue("UMG_CoffeeMake_Time_Panel_AddTime_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_CoffeeMake_Main:_OnAddTimeInAnimFinished()
  self.AddTimeAnimTimer = nil
  self.WidgetBP.UMG_CoffeeMake_Time:PlayAnimation(self.WidgetBP.UMG_CoffeeMake_Time.AddTime_Out)
  self:SetWidgetLuaBindingValue("UMG_CoffeeMake_Time_Panel_AddTime_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_CoffeeMake_Main:_PlayWarningLoop(bPlay)
  if bPlay then
    if not self.bWarningLoopPlaying then
      self.bWarningLoopPlaying = true
      self.WidgetBP.UMG_CoffeeMake_Time:PlayAnimation(self.WidgetBP.UMG_CoffeeMake_Time.Warning_Loop, 0, 0)
    end
  elseif self.bWarningLoopPlaying then
    self.bWarningLoopPlaying = false
    self.WidgetBP.UMG_CoffeeMake_Time:StopAnimation(self.WidgetBP.UMG_CoffeeMake_Time.Warning_Loop)
  end
end

function c_UMG_CoffeeMake_Main:_RefreshProList(StepType)
  if not self.ProcessV2System or not self.ProcessV2System.ProcessData then
    return
  end
  if StepType == self.ProcessV2System.SubModuleConfig.CoffeeMakeProcessStepType.Match then
    _SP.Logger.Log("c_UMG_CoffeeMake_Main:_RefreshProList StepType=Match, do not refresh")
    return
  end
  local CurrentStepType = self:_GetCurrentStepType()
  local CurrentStepNum = self.ParentSubModule.SubModuleConfig.StepTypeToNum[CurrentStepType] or 1
  local bHasFoam = self:_HasMilkFoamForProList()
  local ElementCount = 2
  if self.ProcessV2System:GetHasGrindStep() then
    ElementCount = ElementCount + 1
  end
  if bHasFoam then
    ElementCount = ElementCount + 1
  end
  local ElementList = {}
  for i = 1, ElementCount do
    ElementList[#ElementList + 1] = 0
    if i < ElementCount then
      ElementList[#ElementList + 1] = 1
    end
  end
  self.SelectedIconsByStepType[CurrentStepType] = nil
  self.WidgetBP.UMG_CoffeeMake_Pro_List.List_Completion:SetEntryList(ElementList)
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_Main:_RefreshProList StepNum=%d HasFoam=%s ElementCount=%d", CurrentStepNum, tostring(bHasFoam), #ElementList)
  self:_UpdateProListText(CurrentStepType)
  if CurrentStepType == self.ProcessV2System.SubModuleConfig.CoffeeMakeProcessStepType.SelectBeans then
    self.WidgetBP.UMG_CoffeeMake_Pro_List:PlayAnimation(self.WidgetBP.UMG_CoffeeMake_Pro_List.Common_In)
  end
end

function c_UMG_CoffeeMake_Main:_GetCurrentStepType()
  if self.ProcessV2System and self.ProcessV2System.CurrentStepInstance then
    return self.ProcessV2System.CurrentStepInstance.StepType or 0
  end
  return 0
end

function c_UMG_CoffeeMake_Main:_HasMilkFoamInResults()
  if not self.ProcessV2System then
    return false
  end
  return self.ProcessV2System:HasMilkInAddIns()
end

function c_UMG_CoffeeMake_Main:_HasMilkFoamForProList()
  if not self.ProcessV2System then
    return false
  end
  local T = self.ProcessV2System.SubModuleConfig.CoffeeMakeProcessStepType
  local CurrentStepType = self:_GetCurrentStepType()
  if CurrentStepType == T.AddIns then
    return self:_HasMilkFoamInSelection()
  else
    return self.ProcessV2System:HasMilkInAddIns()
  end
end

function c_UMG_CoffeeMake_Main:_HasMilkFoamInSelection()
  local SelectInsCtrl = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CoffeeMake_Round_Select_2")
  if not SelectInsCtrl or not SelectInsCtrl.SelectedInsIDsByGroup then
    return false
  end
  for _, idMap in pairs(SelectInsCtrl.SelectedInsIDsByGroup) do
    for AddInsID, selected in pairs(idMap) do
      if selected then
        local InsData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CoffeeAddIns, AddInsID)
        if InsData and InsData.bNeedFoam == true then
          return true
        end
      end
    end
  end
  return false
end

function c_UMG_CoffeeMake_Main:_GetStepTypeByNum(StepNum)
  local StepTypeToNum = self.ParentSubModule.SubModuleConfig.StepTypeToNum
  for StepType, Num in pairs(StepTypeToNum) do
    if Num == StepNum then
      return StepType
    end
  end
  return 0
end

function c_UMG_CoffeeMake_Main:_OnProListEntryInit(DelegateID, Index, Widget)
  if not self.ProcessV2System or not self.ProcessV2System.ProcessData then
    return
  end
  local CurrentStepType = self:_GetCurrentStepType()
  local CurrentStepNum = self.ParentSubModule.SubModuleConfig.StepTypeToNum[CurrentStepType] or 1
  local ValidIndex = math.floor(Index / 2) + 1
  local SwitcherIndex = 2
  if CurrentStepNum > ValidIndex then
    SwitcherIndex = 0
  elseif ValidIndex == CurrentStepNum then
    SwitcherIndex = 1
  end
  if Widget.Switcher_State then
    Widget.Switcher_State:SetActiveWidgetIndex(SwitcherIndex)
  end
  if not Widget.Img_icon then
    _SP.Logger.LogFormat("c_UMG_CoffeeMake_Main:_OnProListEntryInit Index=%d ValidIndex=%d SwitcherIndex=%d no Img_icon", Index, ValidIndex, SwitcherIndex)
    return
  end
  if 1 == SwitcherIndex then
    local Cached = self.SelectedIconsByStepType[CurrentStepType]
    local IconPath, bHasIcon
    if Cached then
      IconPath, bHasIcon = Cached.IconPath, Cached.bHasIcon
    else
      IconPath, bHasIcon = self:_GetStepUISelectedIcon(CurrentStepType)
    end
    if not bHasIcon or not IconPath then
      local QTEMappedPath = self.QTEStepTypeToIconPath[CurrentStepType]
      if QTEMappedPath and "" ~= QTEMappedPath then
        IconPath = QTEMappedPath
        bHasIcon = true
      end
    end
    if bHasIcon and IconPath then
      self.IconLoader:LoadIcon(IconPath, self, self._OnProListIconLoaded, Index)
      Widget.Img_icon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Img_icon:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  elseif 0 == SwitcherIndex then
    local CompletedStepNum = ValidIndex
    local CompletedStepType = self:_GetStepTypeByNum(CompletedStepNum)
    local IconPath, bHasIcon = self:_GetStepResultIcon(CompletedStepType)
    if not bHasIcon or not IconPath then
      local QTEMappedPath = self.QTEStepTypeToIconPath[CompletedStepType]
      if QTEMappedPath and "" ~= QTEMappedPath then
        IconPath = QTEMappedPath
        bHasIcon = true
      end
    end
    if bHasIcon and IconPath then
      self.IconLoader:LoadIcon(IconPath, self, self._OnProListIconLoaded, Index)
      Widget.Img_icon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Img_icon:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  else
    Widget.Img_icon:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  Widget:PlayAnimation(Widget.Common_In)
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_Main:_OnProListEntryInit Index=%d ValidIndex=%d SwitcherIndex=%d", Index, ValidIndex, SwitcherIndex)
end

function c_UMG_CoffeeMake_Main:_UpdateProListText(StepType)
  local StepNum = self.ParentSubModule.SubModuleConfig.StepTypeToNum[StepType] or 1
  local NumLocID = self.ParentSubModule.SubModuleConfig.StepNumToLocID[StepNum] or 0
  local TitleLocID = self.ParentSubModule.SubModuleConfig.StepTypeToTitleLocID[StepType] or 0
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_Main:_UpdateProListText StepType=%d StepNum=%d NumLocID=%d TitleLocID=%d", StepType, StepNum, NumLocID, TitleLocID)
  if NumLocID > 0 then
    self:SetWidgetLuaBindingLocalizedText("UMG_CoffeeMake_Pro_List_Text_Num_Text", NumLocID)
  end
  if TitleLocID > 0 then
    self:SetWidgetLuaBindingLocalizedText("UMG_CoffeeMake_Pro_List_Text_Title_Text", TitleLocID)
  end
end

function c_UMG_CoffeeMake_Main:_GetStepResultIcon(StepType)
  if not self.ProcessV2System or not self.ProcessV2System.ProcessData then
    return nil, false
  end
  local ProcessData = self.ProcessV2System.ProcessData
  local T = self.ProcessV2System.SubModuleConfig.CoffeeMakeProcessStepType
  for _, Result in pairs(ProcessData.StepResultList or {}) do
    if Result.StepType == StepType then
      if StepType == T.SelectBeans then
        local IngreID = Result.StepResult.IngreID
        if IngreID and IngreID > 0 then
          local IngreData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CoffeeIngre, IngreID)
          if IngreData and IngreData.IconPath and IngreData.IconPath ~= "" then
            return IngreData.IconPath, true
          end
        end
      elseif StepType == T.AddIns then
        for _, AddInsID in pairs(Result.StepResult.AddInsIDList or {}) do
          local InsData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CoffeeAddIns, AddInsID)
          if InsData and InsData.IconPath and InsData.IconPath ~= "" then
            return InsData.IconPath, true
          end
        end
      end
    end
  end
  return nil, false
end

function c_UMG_CoffeeMake_Main:_GetStepUISelectedIcon(StepType)
  if not self.ProcessV2System then
    return nil, false
  end
  local T = self.ProcessV2System.SubModuleConfig.CoffeeMakeProcessStepType
  if StepType == T.SelectBeans then
    local SelectBeanCtrl = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CoffeeMake_Round_Select_1")
    if SelectBeanCtrl and SelectBeanCtrl.SelectedIngreID and SelectBeanCtrl.SelectedIngreID > 0 then
      local IngreData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CoffeeIngre, SelectBeanCtrl.SelectedIngreID)
      if IngreData and IngreData.IconPath and IngreData.IconPath ~= "" then
        _SP.Logger.LogFormat("c_UMG_CoffeeMake_Main:_GetStepUISelectedIcon SelectBeans IconPath=%s IngreID=%d", IngreData.IconPath, SelectBeanCtrl.SelectedIngreID)
        return IngreData.IconPath, true
      end
    end
  elseif StepType == T.AddIns then
    local SelectInsCtrl = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CoffeeMake_Round_Select_2")
    if SelectInsCtrl and SelectInsCtrl.SelectedInsIDsByGroup then
      for GroupIndex, idMap in pairs(SelectInsCtrl.SelectedInsIDsByGroup) do
        for AddInsID, selected in pairs(idMap) do
          if selected then
            local InsData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CoffeeAddIns, AddInsID)
            if InsData and InsData.IconPath and InsData.IconPath ~= "" then
              _SP.Logger.LogFormat("c_UMG_CoffeeMake_Main:_GetStepUISelectedIcon AddIns IconPath=%s AddInsID=%d", InsData.IconPath, AddInsID)
              return InsData.IconPath, true
            end
          end
        end
      end
    end
  end
  return nil, false
end

function c_UMG_CoffeeMake_Main:_NotifyStepUISelectedIcon(StepType, IconPath, bHasIcon)
  self.SelectedIconsByStepType[StepType] = {IconPath = IconPath, bHasIcon = bHasIcon}
  local CurrentStepType = self:_GetCurrentStepType()
  if CurrentStepType ~= StepType then
    return
  end
  local CurrentStepNum = self.ParentSubModule.SubModuleConfig.StepTypeToNum[StepType] or 1
  local TargetIndex = (CurrentStepNum - 1) * 2
  local ItemWidget = self.WidgetBP.UMG_CoffeeMake_Pro_List.List_Completion:GetEntryWidgetFromItem(TargetIndex)
  if not ItemWidget then
    return
  end
  if not ItemWidget.Img_icon then
    return
  end
  if bHasIcon and IconPath then
    ItemWidget.Img_icon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.IconLoader:LoadIcon(IconPath, self, self._OnProListIconLoaded, TargetIndex)
  else
    ItemWidget.Img_icon:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_Main:_NotifyStepUISelectedIcon StepType=%d IconPath=%s bHasIcon=%s", StepType, tostring(IconPath), tostring(bHasIcon))
end

function c_UMG_CoffeeMake_Main:_OnProListIconLoaded(Texture, Index)
  if not Texture then
    return
  end
  local ItemWidget = self.WidgetBP.UMG_CoffeeMake_Pro_List.List_Completion:GetEntryWidgetFromItem(Index)
  if not ItemWidget or not ItemWidget:IsValid() then
    return
  end
  if ItemWidget.Img_icon then
    ItemWidget.Img_icon:SetBrushFromTexture(Texture)
  end
end

function c_UMG_CoffeeMake_Main:_OnProListEntryReleased(DelegateID, Index, Widget)
end

function c_UMG_CoffeeMake_Main:BindEvent_Btn_Exit_OnClicked()
  _SP.Logger.Log("c_UMG_CoffeeMake_Main:BindEvent_Btn_Exit_OnClicked")
  local ConfirmAndPauseModule = self:GetOtherSubModule("ConfirmAndPause")
  if ConfirmAndPauseModule and ConfirmAndPauseModule:IsParamSet() then
    _SP.Logger.Log("c_UMG_CoffeeMake_Main:BindEvent_Btn_Exit_OnClicked ConfirmAndPauseModule OpenPauseUI")
    ConfirmAndPauseModule:OpenPauseUI()
  end
end

function c_UMG_CoffeeMake_Main:BindEvent_UMG_CoffeeMake_Pro_List_Btn_Refresh_ButtonReleasedEvent()
  _SP.Logger.Log("c_UMG_CoffeeMake_Main:BindEvent_UMG_CoffeeMake_Pro_List_Btn_Refresh_ButtonReleasedEvent")
  self.ParentSubModule:GetStepSystem():OpenRestartPopup()
end

function c_UMG_CoffeeMake_Main:IsLastStep()
  if not self.ProcessV2System or not self.ProcessV2System.ProcessData then
    return false
  end
  local CurrentStepType = self:_GetCurrentStepType()
  if CurrentStepType == self.ProcessV2System.SubModuleConfig.CoffeeMakeProcessStepType.AddIns then
    if self.ProcessV2System:GetHasGrindStep() or self:_HasMilkFoamForProList() then
      return false
    else
      return true
    end
  elseif CurrentStepType == self.ProcessV2System.SubModuleConfig.CoffeeMakeProcessStepType.Grind then
    return true
  elseif CurrentStepType == self.ProcessV2System.SubModuleConfig.CoffeeMakeProcessStepType.Foam then
    return true
  end
  return false
end

function c_UMG_CoffeeMake_Main:_RegisterEvents()
  _SP.Logger.Log("c_UMG_CoffeeMake_Main:_RegisterEvents")
  if self.ProcessV2System then
    self.OnOrderAddHandle = self.ProcessV2System.OnOrderAddDelegate:Register(self, self._OnOrderAdded)
    self.OnOrderTimeoutHandle = self.ProcessV2System.OnOrderTimeoutDelegate:Register(self, self._OnOrderTimeout)
    self.OnMatchHandle = self.ProcessV2System.OnOrderMatchDelegate:Register(self, self._OnOrderMatched)
    self.OnScoreChangedHandle = self.ProcessV2System.OnScoreChangedDelegate:Register(self, self._OnScoreChanged)
    self.OnFeverStateChangedHandle = self.ProcessV2System.OnFeverStateChangedDelegate:Register(self, self._OnFeverStateChanged)
    self.OnLeftTimeChangedHandle = self.ProcessV2System.OnLeftTimeChangedDelegate:Register(self, self._OnLeftTimeChanged)
    self.OnNewOrderStartHandle = self.ProcessV2System.OnNewOrderStartDelegate:Register(self, self._RefreshProList)
    self.OnStepEnterFinishedHandle = self.ProcessV2System.OnStepEnterFinishedDelegate:Register(self, self._OnStepEnterFinished)
    self.OnGameplayPausedHandle = self.ProcessV2System.OnGameplayPausedDelegate:Register(self, self._OnGameplayPaused)
  end
end

function c_UMG_CoffeeMake_Main:_ClearEvents()
  _SP.Logger.Log("c_UMG_CoffeeMake_Main:_ClearEvents")
  if self.ProcessV2System then
    if self.OnOrderAddHandle then
      self.ProcessV2System.OnOrderAddDelegate:UnRegister(self.OnOrderAddHandle)
      self.OnOrderAddHandle = nil
    end
    if self.OnOrderTimeoutHandle then
      self.ProcessV2System.OnOrderTimeoutDelegate:UnRegister(self.OnOrderTimeoutHandle)
      self.OnOrderTimeoutHandle = nil
    end
    if self.OnMatchHandle then
      self.ProcessV2System.OnOrderMatchDelegate:UnRegister(self.OnMatchHandle)
      self.OnMatchHandle = nil
    end
    if self.OnScoreChangedHandle then
      self.ProcessV2System.OnScoreChangedDelegate:UnRegister(self.OnScoreChangedHandle)
      self.OnScoreChangedHandle = nil
    end
    if self.OnFeverStateChangedHandle then
      self.ProcessV2System.OnFeverStateChangedDelegate:UnRegister(self.OnFeverStateChangedHandle)
      self.OnFeverStateChangedHandle = nil
    end
    if self.OnLeftTimeChangedHandle then
      self.ProcessV2System.OnLeftTimeChangedDelegate:UnRegister(self.OnLeftTimeChangedHandle)
      self.OnLeftTimeChangedHandle = nil
    end
    if self.OnNewOrderStartHandle then
      self.ProcessV2System.OnNewOrderStartDelegate:UnRegister(self.OnNewOrderStartHandle)
      self.OnNewOrderStartHandle = nil
    end
    if self.OnStepEnterFinishedHandle then
      self.ProcessV2System.OnStepEnterFinishedDelegate:UnRegister(self.OnStepEnterFinishedHandle)
      self.OnStepEnterFinishedHandle = nil
    end
    if self.OnGameplayPausedHandle then
      self.ProcessV2System.OnGameplayPausedDelegate:UnRegister(self.OnGameplayPausedHandle)
      self.OnGameplayPausedHandle = nil
    end
  end
end

function c_UMG_CoffeeMake_Main:_OnStepEnterFinished(StepType)
  if StepType == self.ProcessV2System.SubModuleConfig.CoffeeMakeProcessStepType.Foam and self.ProcessV2System:GetHasGrindStep() then
    self:_RefreshProList(StepType)
  end
end

function c_UMG_CoffeeMake_Main:_OnGameplayPaused(bPaused)
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_Main:_OnGameplayPaused bPaused=%s", tostring(bPaused))
  if bPaused then
    self.WidgetBP.MoviePlayerPanel_BG_1:Pause()
    self.WidgetBP.MoviePlayerPanel_BG_2:Pause()
    self.WidgetBP:PlayAnimationReverse(self.WidgetBP.UI_In)
    self.ParentSubModule:GetStepSystem():SetCurStepWidgetShow(false)
  else
    self.WidgetBP.MoviePlayerPanel_BG_1:Play()
    self.WidgetBP.MoviePlayerPanel_BG_2:Play()
    self.WidgetBP:PlayAnimation(self.WidgetBP.UI_In)
    self.ParentSubModule:GetStepSystem():SetCurStepWidgetShow(true)
  end
end

function c_UMG_CoffeeMake_Main:OnInputDeviceChanged(DeviceType)
  if DeviceType == UE.EHardwareDevicePrimaryType.Gamepad then
    self:SetWidgetLuaBindingValue("InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_CoffeeMake_Pro_List_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_CoffeeMake_Pro_List_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CoffeeMake_Main:OpenAndPlayMovie(MoviePath, bLoop)
  if not MoviePath then
    _SP.Logger.LogWarn("c_UMG_CoffeeMake_Main:OpenAndPlayMovie MoviePath is nil, MoviePath: %s", tostring(MoviePath))
    return
  end
  if self.PlayingMoviePath == MoviePath then
    _SP.Logger.LogFormat("c_UMG_CoffeeMake_Main:OpenAndPlayMovie Movie is already playing, MoviePath: %s", tostring(MoviePath))
    return
  end
  local RealMoviePath = _SP.PathUtil.GetMoviePath(MoviePath)
  if not RealMoviePath then
    _SP.Logger.LogWarn("c_UMG_CoffeeMake_Main:OpenAndPlayMovie RealMoviePath is nil, MoviePath: %s", tostring(MoviePath))
    return
  end
  self.PlayingMoviePath = MoviePath
  local NextPanelName = self:_GetIdlePanelName()
  local NextPanel = self.WidgetBP[NextPanelName]
  if not NextPanel then
    _SP.Logger.LogWarn("c_UMG_CoffeeMake_Main:OpenAndPlayMovie NextPanel is nil, NextPanelName: %s", tostring(NextPanelName))
    return
  end
  if self.PendingPanelName and self.PendingPanelName ~= NextPanelName then
    local PendingPanel = self.WidgetBP[self.PendingPanelName]
    if PendingPanel then
      PendingPanel:Close()
      PendingPanel:SetVisibility(UE.ESlateVisibility.Hidden)
    end
  end
  self.PendingPanelName = NextPanelName
  local NextPanel = self.WidgetBP[NextPanelName]
  if NextPanel then
    self._bNeedLooping = bLoop and true or false
    NextPanel:OpenSourceByPath(RealMoviePath, true)
  end
end

function c_UMG_CoffeeMake_Main:_RealPlayMovie(DelegateID, Index)
  local NewPanel = self.WidgetBP[self.PendingPanelName]
  if not NewPanel then
    _SP.Logger.LogWarn("c_UMG_CoffeeMake_Main:_RealPlayMovie PendingPanel is nil")
    return
  end
  _SP.Logger.LogFormat("c_UMG_CoffeeMake_Main:_RealPlayMovie MoviewPanel=%s, bNeedLooping=%s", tostring(self.PendingPanelName), tostring(self._bNeedLooping))
  if self.ClosePanelName then
    self:_ClosePanel()
  end
  NewPanel:SetLooping(self._bNeedLooping)
  NewPanel:Play()
  if not self.ClosePanelName and not self.ActivePanelName then
    NewPanel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.ActivePanelName = self.PendingPanelName
    local IdlePanelName = self:_GetIdlePanelName()
    local IdlePanel = self.WidgetBP[IdlePanelName]
    if IdlePanel then
      IdlePanel:SetVisibility(UE.ESlateVisibility.Hidden)
    end
  else
    self.ClosePanelDelay = 0.2
    self.ClosePanelName = self.ActivePanelName
  end
  self.ActivePanelName = self.PendingPanelName
  self.PendingPanelName = nil
end

function c_UMG_CoffeeMake_Main:_ClosePanel()
  local OldPanel = self.WidgetBP[self.ClosePanelName]
  if OldPanel then
    OldPanel:SetVisibility(UE.ESlateVisibility.Hidden)
    OldPanel:Close()
  end
  self.ClosePanelName = nil
  self.ClosePanelDelay = nil
end

function c_UMG_CoffeeMake_Main:StopMovie()
  if self.PlayingMoviePath then
    self.WidgetBP.MoviePlayerPanel_BG_1:SetVisibility(UE.ESlateVisibility.Hidden)
    self.WidgetBP.MoviePlayerPanel_BG_2:SetVisibility(UE.ESlateVisibility.Hidden)
    self.WidgetBP.MoviePlayerPanel_BG_1:Close()
    self.WidgetBP.MoviePlayerPanel_BG_2:Close()
    self.PlayingMoviePath = nil
    self.PendingPanelName = nil
    self.ClosePanelName = nil
    self.ClosePanelDelay = nil
    self.ActivePanelName = "MoviePlayerPanel_BG_1"
  end
end

function c_UMG_CoffeeMake_Main:_GetIdlePanelName()
  if self.ActivePanelName == "MoviePlayerPanel_BG_2" then
    return "MoviePlayerPanel_BG_1"
  else
    return "MoviePlayerPanel_BG_2"
  end
end

return c_UMG_CoffeeMake_Main
