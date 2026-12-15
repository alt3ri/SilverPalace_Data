local c_UMG_BattleTutorialInfo_MoveList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local SkillEntryType = 0
local TeamEntryType = 1
local ArrowEntryType = 2
local RoleSlotCount = 4

function c_UMG_BattleTutorialInfo_MoveList:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_RoleIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_RoleIcon_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_RoleIcon_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_RoleIcon_1_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.GroupSkillBinds = {}
  self.GroupSkillSteps = {}
  self.GroupSkillEntryCounts = {}
  self.GroupSkillEntryMeta = {}
  self.AppliedSkillWidgets = {}
  self.MoveGroupList = nil
  self:GetIconLoader()
  self:BindMoveListDelegates()
end

function c_UMG_BattleTutorialInfo_MoveList:OnShow()
  self:BindInputDeviceChanged()
  self:ApplyRoleSwitchPrompts(nil)
end

function c_UMG_BattleTutorialInfo_MoveList:OnHidden()
  self.LastAppliedCharacterIndex = nil
  self.HeaderElementIconPath = nil
  self:CancelLoadIcon(self, self.OnHeaderElementIconLoaded)
  self:StopFillMoveTick()
  self:UnbindInputDeviceChanged()
end

function c_UMG_BattleTutorialInfo_MoveList:OnUnInitialize()
  self:StopFillMoveTick()
  self:UnbindInputDeviceChanged()
  self:UnbindMoveListDelegates()
  self:ClearGroupSkillBinds()
  self:ClearRoleButtonBinds()
  self:CancelAllLoadIcon()
end

function c_UMG_BattleTutorialInfo_MoveList:BindMoveListDelegates()
  if self.MoveListInitHandle then
    return
  end
  local ListWidget = self.WidgetBP and self.WidgetBP.UniFallView_Move
  if nil == ListWidget or nil == ListWidget.BP_OnEntryInitialized or nil == ListWidget.BP_OnEntryReleased then
    return
  end
  self.MoveListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(ListWidget.BP_OnEntryInitialized, self, self.OnMoveEntryInitialized)
  self.MoveListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(ListWidget.BP_OnEntryReleased, self, self.OnMoveEntryReleased)
end

function c_UMG_BattleTutorialInfo_MoveList:OnMoveEntryInitialized(DelegateID, Index, Widget)
  local Group = self.MoveGroupList and self.MoveGroupList[Index + 1]
  if nil == Widget or nil == Group then
    if not self.MoveEntryMissLogged then
      self.MoveEntryMissLogged = true
      _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo move entry miss index=%s widgetNil=%s groupNil=%s", tostring(Index), tostring(nil == Widget), tostring(nil == Group))
    end
    return
  end
  if not self.MoveEntryLogged then
    self.MoveEntryLogged = true
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo move entry CustomView_Multi=%s CharShow_IntroductionTitle=%s title=%s", tostring(nil ~= Widget.CustomView_Multi), tostring(nil ~= Widget.CharShow_IntroductionTitle), tostring(Group.QuestPanelTitleID))
  end
  self:ApplyMoveTitle(Widget, Group.QuestPanelTitleID, Group.QuestPanelContentID)
  local SkillList = Widget.CustomView_Multi
  if nil == SkillList then
    return
  end
  self:BindGroupSkillList(Index, SkillList, Group)
end

function c_UMG_BattleTutorialInfo_MoveList:OnMoveEntryReleased(DelegateID, Index, Widget)
  self:UnbindGroupSkillList(Index)
end

function c_UMG_BattleTutorialInfo_MoveList:UnbindMoveListDelegates()
  if self.MoveListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MoveListInitHandle)
    self.MoveListInitHandle = nil
  end
  if self.MoveListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MoveListReleaseHandle)
    self.MoveListReleaseHandle = nil
  end
end

function c_UMG_BattleTutorialInfo_MoveList:ClearGroupSkillBinds()
  if self.GroupSkillBinds == nil then
    return
  end
  for Index, _ in pairs(self.GroupSkillBinds) do
    self:UnbindGroupSkillList(Index)
  end
end

function c_UMG_BattleTutorialInfo_MoveList:ShouldHideTeamComment(TextID)
  if type(TextID) ~= "number" or TextID <= 0 then
    return true
  end
  local Config = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local DefaultTextID = Config and Config.DefaultTeamEntryTextID
  return TextID == DefaultTextID
end

function c_UMG_BattleTutorialInfo_MoveList:GetMoveNodeEntry(GroupIndex, EntryIndex)
  local MetaList = self.GroupSkillEntryMeta and self.GroupSkillEntryMeta[GroupIndex]
  local Meta = MetaList and MetaList[EntryIndex + 1]
  if nil == Meta then
    return nil, nil
  end
  local StepList = self.GroupSkillSteps and self.GroupSkillSteps[GroupIndex]
  local Step = StepList and StepList[Meta.StepIndex]
  return Meta.EntryType, Step
end

function c_UMG_BattleTutorialInfo_MoveList:BindGroupSkillList(Index, SkillList, Group)
  local Existing = self.GroupSkillBinds and self.GroupSkillBinds[Index]
  if Existing and Existing.SkillList == SkillList and Existing.EntryListSet then
    return
  end
  self:UnbindGroupSkillList(Index)
  if SkillList.BP_OnEntryInitialized == nil or nil == SkillList.SetEntryList then
    if not self.SkillListApiLogged then
      self.SkillListApiLogged = true
      _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_MoveList CustomView_Multi missing list api")
    end
    return
  end
  local FinishHandle
  if SkillList.BP_OnListInitFinished then
    FinishHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(SkillList.BP_OnListInitFinished, self, self.OnGroupSkillListFinished, Index)
  end
  self.GroupSkillBinds[Index] = {
    InitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(SkillList.BP_OnEntryInitialized, self, self.OnMoveNodeEntryInitialized, Index),
    FinishHandle = FinishHandle,
    SkillList = SkillList,
    EntryListSet = true
  }
  local StepList = Group.StepList or {}
  self.GroupSkillSteps[Index] = StepList
  local EntryTypes = {}
  local EntryMeta = {}
  local HiddenTeamCount = 0
  local StepCount = #StepList
  for StepIndex = 1, StepCount do
    local Step = StepList[StepIndex]
    EntryTypes[#EntryTypes + 1] = SkillEntryType
    EntryMeta[#EntryMeta + 1] = {EntryType = SkillEntryType, StepIndex = StepIndex}
    if self:ShouldHideTeamComment(Step and Step.BottomCommandDesc) then
      HiddenTeamCount = HiddenTeamCount + 1
    else
      EntryTypes[#EntryTypes + 1] = TeamEntryType
      EntryMeta[#EntryMeta + 1] = {EntryType = TeamEntryType, StepIndex = StepIndex}
    end
    if StepIndex < StepCount then
      EntryTypes[#EntryTypes + 1] = ArrowEntryType
      EntryMeta[#EntryMeta + 1] = {EntryType = ArrowEntryType, StepIndex = StepIndex}
    end
  end
  if nil == self.GroupSkillEntryMeta then
    self.GroupSkillEntryMeta = {}
  end
  self.GroupSkillEntryMeta[Index] = EntryMeta
  if not self.EntryTypeLogged then
    self.EntryTypeLogged = true
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo move entry types count=%s hiddenTeam=%s teamType=%s arrowType=%s", tostring(#EntryTypes), tostring(HiddenTeamCount), tostring(TeamEntryType), tostring(ArrowEntryType))
  end
  if nil == self.GroupSkillEntryCounts then
    self.GroupSkillEntryCounts = {}
  end
  self.GroupSkillEntryCounts[Index] = #EntryTypes
  SkillList:SetEntryList(EntryTypes)
  if not self.SetEntryListLogged then
    self.SetEntryListLogged = true
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo set entry list once group=%s entries=%s", tostring(Index), tostring(#EntryTypes))
  end
  self:FillGroupSkillEntries(Index, SkillList)
end

function c_UMG_BattleTutorialInfo_MoveList:UnbindGroupSkillList(Index)
  local BindInfo = self.GroupSkillBinds and self.GroupSkillBinds[Index]
  if nil == BindInfo then
    return
  end
  if BindInfo.InitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.InitHandle)
  end
  if BindInfo.FinishHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.FinishHandle)
  end
  self.GroupSkillBinds[Index] = nil
  if self.GroupSkillSteps then
    self.GroupSkillSteps[Index] = nil
  end
  if self.GroupSkillEntryCounts then
    self.GroupSkillEntryCounts[Index] = nil
  end
  if self.GroupSkillEntryMeta then
    self.GroupSkillEntryMeta[Index] = nil
  end
  if self.AppliedSkillWidgets then
    local Prefix = tostring(Index) .. ":"
    for Key, _ in pairs(self.AppliedSkillWidgets) do
      if string.sub(Key, 1, #Prefix) == Prefix then
        self.AppliedSkillWidgets[Key] = nil
      end
    end
  end
end

function c_UMG_BattleTutorialInfo_MoveList:OnGroupSkillListFinished(DelegateID, GroupIndex)
  self:FillGroupSkillEntries(GroupIndex)
end

function c_UMG_BattleTutorialInfo_MoveList:OnMoveNodeEntryInitialized(DelegateID, Index, Widget, GroupIndex)
  if nil == Widget then
    return false
  end
  local ApplyKey = tostring(GroupIndex) .. ":" .. tostring(Index)
  if self.AppliedSkillWidgets and self.AppliedSkillWidgets[ApplyKey] == Widget then
    return true
  end
  local EntryType, Step = self:GetMoveNodeEntry(GroupIndex, Index)
  if nil == EntryType or nil == Step then
    return false
  end
  local Filled = false
  if EntryType == SkillEntryType then
    Filled = self:OnSkillNodeInitialized(Widget, Step, GroupIndex, Index)
  elseif EntryType == TeamEntryType then
    Filled = self:OnTeamNodeInitialized(Widget, Step, GroupIndex, Index)
  else
    Filled = self:OnArrowNodeInitialized(Widget, Step, GroupIndex, Index)
  end
  if true ~= Filled then
    return false
  end
  self:MarkSkillEntryApplied(ApplyKey, Widget)
  return true
end

function c_UMG_BattleTutorialInfo_MoveList:BindInputDeviceChanged()
  if self.InputDeviceChangedHandle or _SP.GameSettingSystem == nil then
    return
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_BattleTutorialInfo_MoveList:UnbindInputDeviceChanged()
  if self.InputDeviceChangedHandle and _SP.GameSettingSystem then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
end

function c_UMG_BattleTutorialInfo_MoveList:OnInputDeviceChanged(InputDeviceType)
  for ApplyKey, Widget in pairs(self.AppliedSkillWidgets or {}) do
    local GroupText, EntryText = string.match(ApplyKey, "^(%d+):(%d+)$")
    local GroupIndex = tonumber(GroupText)
    local EntryIndex = tonumber(EntryText)
    if GroupIndex and EntryIndex and UE.UKismetSystemLibrary.IsValid(Widget) then
      local EntryType, Step = self:GetMoveNodeEntry(GroupIndex, EntryIndex)
      if EntryType == SkillEntryType and Step then
        self:ApplySkillInputPrompt(Widget, Step.CommandIcon, InputDeviceType)
      end
    end
  end
  self:ApplyRoleSwitchPrompts(InputDeviceType)
end

function c_UMG_BattleTutorialInfo_MoveList:OnMockRoleClicked(DelegateID, SlotIndex)
  local Info = self.MoveCharacters and self.MoveCharacters[SlotIndex]
  if nil == Info or self.SelectedCharacterIndex == SlotIndex then
    return
  end
  self.SelectedCharacterIndex = SlotIndex
  self:PlayAnimation("RefreshAnim")
  self:Refresh()
end

function c_UMG_BattleTutorialInfo_MoveList:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if nil == UIInputEvent or nil == _SP.DataManager or nil == _SP.DataManager.DataEnumTypeConfig then
    return false
  end
  local LogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  local Key = UIInputEvent.InputLogicKey
  local Step
  if Key == LogicKey.LK_Gamepad_LB then
    Step = -1
  elseif Key == LogicKey.LK_Gamepad_RB then
    Step = 1
  end
  if nil == Step then
    return false
  end
  if not bIsTrigger then
    return true
  end
  local bActive = self:IsMoveListPageActive()
  local Occupied = self:CollectOccupiedRoleSlots()
  _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo role switch key=%s active=%s selected=%s count=%s", tostring(Key), tostring(bActive), tostring(self.SelectedCharacterIndex), tostring(#Occupied))
  if not bActive then
    return true
  end
  self:SelectAdjacentRole(Step)
  return true
end

function c_UMG_BattleTutorialInfo_MoveList:Refresh()
  self:BindMoveListDelegates()
  local UISystem = self:GetSubModuleSystem("BattleTutorialInfoUISystem")
  local Characters = UISystem and UISystem:GetTeamMoveCharacters() or nil
  self.MoveCharacters = Characters
  if self.MoveCharacters == nil or nil == self.SelectedCharacterIndex or nil == self.MoveCharacters[self.SelectedCharacterIndex] then
    local Occupied = self:CollectOccupiedRoleSlots()
    self.SelectedCharacterIndex = Occupied[1]
  end
  local Selected
  if Characters and self.SelectedCharacterIndex then
    Selected = Characters[self.SelectedCharacterIndex]
  end
  local MoveList
  if UISystem and Selected then
    MoveList = UISystem:GetMoveList(Selected.CharacterID)
  elseif UISystem then
    MoveList = UISystem:GetMoveList(nil)
  end
  self:ApplyMockRoleIcons(Selected)
  self.MoveGroupList = MoveList
  local Count = 0
  if MoveList then
    Count = #MoveList
  end
  local ListWidget = self.WidgetBP and self.WidgetBP.UniFallView_Move
  _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo move controller refresh count=%s listNil=%s", tostring(Count), tostring(nil == ListWidget))
  if nil == ListWidget then
    if not self.MoveListMissingLogged then
      self.MoveListMissingLogged = true
      _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_MoveList:Refresh UniFallView_Move nil")
    end
    return
  end
  self:ClearGroupSkillBinds()
  self.AppliedSkillWidgets = {}
  self.FillRetryLogged = nil
  self.FillSkillHitLogged = nil
  self.FillSkillMissLogged = nil
  self.SkillButtonWaitLogged = nil
  self.SkillCellLogged = nil
  self.SkillPartMissLogged = nil
  self.SetEntryListLogged = nil
  ListWidget:BP_SetListItems(Count)
  self.FillMoveRetry = 0
  self:ScheduleFillMoveEntries()
end

function c_UMG_BattleTutorialInfo_MoveList:ScheduleFillMoveEntries()
  self:StopFillMoveTick()
  if _SP.LuaCoreTicker == nil or nil == _SP.LuaCoreTicker.RegisterLuaCoreTick then
    return
  end
  self.FillMoveTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnFillMoveTick)
end

function c_UMG_BattleTutorialInfo_MoveList:StopFillMoveTick()
  if self.FillMoveTickHandle and _SP.LuaCoreTicker and _SP.LuaCoreTicker.UnRegisterLuaCoreTick then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.FillMoveTickHandle)
  end
  self.FillMoveTickHandle = nil
end

function c_UMG_BattleTutorialInfo_MoveList:CountReadyMoveTitles()
  local ListWidget = self.WidgetBP and self.WidgetBP.UniFallView_Move
  local Count = self.MoveGroupList and #self.MoveGroupList or 0
  if nil == ListWidget or nil == ListWidget.GetEntryWidgetFromItem or Count <= 0 then
    return 0, Count
  end
  local Ready = 0
  for Index = 0, Count - 1 do
    if ListWidget:GetEntryWidgetFromItem(Index) then
      Ready = Ready + 1
    end
  end
  return Ready, Count
end

function c_UMG_BattleTutorialInfo_MoveList:RefillAllSkillEntries()
  local Count = self.MoveGroupList and #self.MoveGroupList or 0
  if Count <= 0 then
    return false
  end
  local AllReady = true
  for Index = 0, Count - 1 do
    local BindInfo = self.GroupSkillBinds and self.GroupSkillBinds[Index]
    if nil == BindInfo or BindInfo.EntryListSet ~= true then
      AllReady = false
    elseif true ~= self:FillGroupSkillEntries(Index) then
      AllReady = false
    end
  end
  return AllReady
end

function c_UMG_BattleTutorialInfo_MoveList:EnsureMoveEntryListsOnce()
  local ListWidget = self.WidgetBP and self.WidgetBP.UniFallView_Move
  local Count = self.MoveGroupList and #self.MoveGroupList or 0
  if nil == ListWidget or nil == ListWidget.GetEntryWidgetFromItem or Count <= 0 then
    return
  end
  for Index = 0, Count - 1 do
    local Widget = ListWidget:GetEntryWidgetFromItem(Index)
    local Group = self.MoveGroupList[Index + 1]
    if Widget and Group then
      self:ApplyMoveTitle(Widget, Group.QuestPanelTitleID, Group.QuestPanelContentID)
    end
    local SkillList = Widget and Widget.CustomView_Multi
    if SkillList and Group then
      local BindInfo = self.GroupSkillBinds and self.GroupSkillBinds[Index]
      if not BindInfo or BindInfo.SkillList ~= SkillList or not BindInfo.EntryListSet then
        self:BindGroupSkillList(Index, SkillList, Group)
      end
    end
  end
end

function c_UMG_BattleTutorialInfo_MoveList:OnFillMoveTick()
  self.FillMoveRetry = (self.FillMoveRetry or 0) + 1
  local TitleReady, TitleCount = self:CountReadyMoveTitles()
  if not self.FillRetryLogged then
    self.FillRetryLogged = true
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo fill retry=%s titleReady=%s/%s", tostring(self.FillMoveRetry), tostring(TitleReady), tostring(TitleCount))
  end
  if TitleCount <= 0 then
    self:StopFillMoveTick()
    return
  end
  self:EnsureMoveEntryListsOnce()
  local SkillReady = self:RefillAllSkillEntries()
  if TitleCount <= TitleReady and SkillReady then
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo fill skill ready retry=%s titles=%s/%s", tostring(self.FillMoveRetry), tostring(TitleReady), tostring(TitleCount))
    self:StopFillMoveTick()
    return
  end
  if 30 == self.FillMoveRetry or 90 == self.FillMoveRetry then
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo fill waiting retry=%s titleReady=%s/%s skillReady=%s", tostring(self.FillMoveRetry), tostring(TitleReady), tostring(TitleCount), tostring(true == SkillReady))
  end
end

function c_UMG_BattleTutorialInfo_MoveList:BindEvent_UniFallView_Move_BP_OnEntryInitialized(Index, Widget)
  self:OnMoveEntryInitialized(nil, Index, Widget)
end

function c_UMG_BattleTutorialInfo_MoveList:BindEvent_UniFallView_Move_BP_OnEntryReleased(Index, Widget)
  self:OnMoveEntryReleased(nil, Index, Widget)
end

function c_UMG_BattleTutorialInfo_MoveList:BindEvent_UniFallView_Move_BP_OnListInitFinished()
  self:FillMoveEntries()
end

function c_UMG_BattleTutorialInfo_MoveList:FillMoveEntries()
  local ListWidget = self.WidgetBP and self.WidgetBP.UniFallView_Move
  local Count = self.MoveGroupList and #self.MoveGroupList or 0
  if not self.FillMoveLogged then
    self.FillMoveLogged = true
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo fill move entries count=%s listNil=%s", tostring(Count), tostring(nil == ListWidget))
  end
  if nil == ListWidget or nil == ListWidget.GetEntryWidgetFromItem then
    return
  end
  for Index = 0, Count - 1 do
    local Widget = ListWidget:GetEntryWidgetFromItem(Index)
    self:OnMoveEntryInitialized(nil, Index, Widget)
  end
end

function c_UMG_BattleTutorialInfo_MoveList:FillGroupSkillEntries(GroupIndex, SkillList)
  if nil == SkillList then
    local BindInfo = self.GroupSkillBinds and self.GroupSkillBinds[GroupIndex]
    SkillList = BindInfo and BindInfo.SkillList
  end
  local Count = self.GroupSkillEntryCounts and self.GroupSkillEntryCounts[GroupIndex] or 0
  if nil == SkillList or nil == SkillList.GetEntryWidgetFromItem then
    return false
  end
  if Count <= 0 then
    return true
  end
  local SkillExpected = 0
  local SkillGot = 0
  for EntryIndex = 0, Count - 1 do
    local EntryType = self:GetMoveNodeEntry(GroupIndex, EntryIndex)
    local Widget = SkillList:GetEntryWidgetFromItem(EntryIndex)
    local Filled = false
    if Widget then
      Filled = self:OnMoveNodeEntryInitialized(nil, EntryIndex, Widget, GroupIndex) == true
    end
    if EntryType == SkillEntryType then
      SkillExpected = SkillExpected + 1
      if Filled then
        SkillGot = SkillGot + 1
      elseif Widget and not self.SkillButtonWaitLogged then
        self.SkillButtonWaitLogged = true
        _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo skill button pending group=%s entry=%s", tostring(GroupIndex), tostring(EntryIndex))
      end
    end
  end
  local Ready = SkillExpected <= SkillGot and SkillExpected > 0
  if Ready then
    if not self.FillSkillHitLogged then
      self.FillSkillHitLogged = true
      _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo fill skill entries group=%s count=%s buttons=%s", tostring(GroupIndex), tostring(Count), tostring(SkillGot))
    end
  elseif not self.FillSkillMissLogged then
    self.FillSkillMissLogged = true
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo fill skill entries empty group=%s count=%s buttons=%s", tostring(GroupIndex), tostring(Count), tostring(SkillGot))
  end
  if SkillExpected <= 0 then
    return true
  end
  return Ready
end

function c_UMG_BattleTutorialInfo_MoveList:MarkSkillEntryApplied(ApplyKey, Widget)
  if self.AppliedSkillWidgets == nil then
    self.AppliedSkillWidgets = {}
  end
  self.AppliedSkillWidgets[ApplyKey] = Widget
end

function c_UMG_BattleTutorialInfo_MoveList:GetCommandText(TextID)
  if type(TextID) ~= "number" or TextID <= 0 then
    return nil
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(TextID)
end

function c_UMG_BattleTutorialInfo_MoveList:OnSkillNodeInitialized(Widget, Step, GroupIndex, EntryIndex)
  local SkillImage = Widget.Image_Icon
  local NeedImage = Step.SkillIconPath ~= nil and Step.SkillIconPath ~= ""
  if nil == Widget.Skills_Combo or NeedImage and nil == SkillImage then
    if not self.SkillPartMissLogged then
      self.SkillPartMissLogged = true
      _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo skill part miss group=%s entry=%s nested=%s combo=%s image=%s path=%s", tostring(GroupIndex), tostring(EntryIndex), tostring(nil ~= Widget.UMG_Skills_Button), tostring(nil ~= Widget.Skills_Combo), tostring(nil ~= SkillImage), tostring(Step.SkillIconPath))
    end
    return false
  end
  if not self.SkillCellLogged then
    self.SkillCellLogged = true
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo move skill cell nested=%s image=%s method=%s path=%s name=%s", tostring(nil ~= Widget.UMG_Skills_Button), tostring(nil ~= SkillImage), tostring(nil ~= Widget.Text_Method), tostring(Step.SkillIconPath), tostring(Step.TopCommandDesc))
  end
  local MethodText = Widget.Text_Method
  if MethodText and MethodText.SetText then
    MethodText:SetText(self:GetCommandText(Step.TopCommandDesc) or "")
  end
  self:ApplySkillInputPrompt(Widget, Step.CommandIcon)
  self:CollapseSkillCombo(Widget)
  if SkillImage and SkillImage.SetVisibility then
    SkillImage:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if SkillImage and Step.SkillIconPath and Step.SkillIconPath ~= "" then
    self:LoadIcon(Step.SkillIconPath, self, self.OnSkillIconLoaded, SkillImage)
  end
  return true
end

function c_UMG_BattleTutorialInfo_MoveList:OnTeamNodeInitialized(Widget, Step, GroupIndex, EntryIndex)
  if Widget.SetVisibility == nil then
    return true
  end
  local TextID = Step and Step.BottomCommandDesc
  local HideDefault = self:ShouldHideTeamComment(TextID)
  local TextWidget = Widget.RichText_Team
  if not self.CommentEntryLogged then
    self.CommentEntryLogged = true
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo move comment rich=%s bottom=%s top=%s hideDefault=%s", tostring(nil ~= TextWidget), tostring(TextID), tostring(Step and Step.TopCommandDesc), tostring(HideDefault))
  end
  if HideDefault then
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return true
  end
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if TextWidget and TextWidget.SetText then
    TextWidget:SetText(self:GetCommandText(TextID) or "")
  end
  return true
end

function c_UMG_BattleTutorialInfo_MoveList:OnArrowNodeInitialized(Widget, Step, GroupIndex, EntryIndex)
  return true
end

function c_UMG_BattleTutorialInfo_MoveList:ApplyRoleSwitchPrompts(InputDeviceType)
  local DeviceType = InputDeviceType
  if nil == DeviceType and _SP.GameSettingSystem then
    DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  end
  local bGamepad = DeviceType == UE.EHardwareDevicePrimaryType.Gamepad
  local LeftText = ""
  local RightText = ""
  local Visibility = UE.ESlateVisibility.Collapsed
  if bGamepad then
    LeftText = "<img id=\"Gamepad_LeftShoulder\"/>"
    RightText = "<img id=\"Gamepad_RightShoulder\"/>"
    Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  self:SetWidgetLuaBindingValue("InputPrompt_RoleIcon_Txt_Key_Text", LeftText)
  self:SetWidgetLuaBindingValue("InputPrompt_RoleIcon_1_Txt_Key_Text", RightText)
  self:SetWidgetLuaBindingValue("InputPrompt_RoleIcon_Visibility", Visibility)
  self:SetWidgetLuaBindingValue("InputPrompt_RoleIcon_1_Visibility", Visibility)
  if nil == self.RolePromptLogged then
    self.RolePromptLogged = {}
  end
  local LogKey = tostring(DeviceType)
  if not self.RolePromptLogged[LogKey] then
    self.RolePromptLogged[LogKey] = true
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo role prompt device=%s gamepad=%s", tostring(DeviceType), tostring(bGamepad))
  end
end

function c_UMG_BattleTutorialInfo_MoveList:GetSkillPromptKey(CommandIcon, InputDeviceType)
  local Config = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local ActionMap = Config and Config.CommandIconActionName
  local ActionName = ActionMap and CommandIcon and ActionMap[CommandIcon]
  if nil == ActionName then
    return nil
  end
  local GameSetting = self:GetOtherSubModule("GameSettingSubModule")
  if nil == GameSetting then
    return nil
  end
  local Fighting = _SP.DataManager.DataEnumTypeConfig.InputState.Fighting
  local Key = GameSetting:GetPlayerMappingCurrentKeyByState(ActionName, InputDeviceType, Fighting)
  if not GameSetting:IsValidMappingKey(Key) and InputDeviceType == UE.EHardwareDevicePrimaryType.Gamepad and nil ~= Fighting then
    local InputSystem = self:GetOtherSubModule("InputSystem")
    if nil ~= InputSystem and nil ~= InputSystem.GetGamepadMappingKeyFromConfig then
      Key = InputSystem:GetGamepadMappingKeyFromConfig(ActionName, Fighting)
    end
  end
  if not GameSetting:IsValidMappingKey(Key) then
    Key = GameSetting:GetPlayerMappingCurrentKey(ActionName)
  end
  if not GameSetting:IsValidMappingKey(Key) then
    return nil
  end
  return tostring(Key)
end

function c_UMG_BattleTutorialInfo_MoveList:ApplySkillInputPrompt(Widget, CommandIcon, InputDeviceType)
  local Prompt = Widget and Widget.UMG_InputPrompt
  local TextWidget = Prompt and Prompt.Txt_Key
  if nil == TextWidget or nil == TextWidget.SetText then
    return
  end
  local DeviceType = InputDeviceType
  local CanReadDevice = true
  if nil == DeviceType then
    if nil == _SP.GameSettingSystem then
      CanReadDevice = false
    else
      DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
    end
  end
  local Key
  if CanReadDevice and DeviceType ~= UE.EHardwareDevicePrimaryType.Touch then
    Key = self:GetSkillPromptKey(CommandIcon, DeviceType)
  end
  local LogKey = tostring(DeviceType) .. "|" .. tostring(CommandIcon)
  if nil == self.SkillPromptLogged then
    self.SkillPromptLogged = {}
  end
  if not self.SkillPromptLogged[LogKey] then
    self.SkillPromptLogged[LogKey] = true
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo skill prompt device=%s command=%s key=%s", tostring(DeviceType), tostring(CommandIcon), tostring(Key))
  end
  if nil == Key then
    TextWidget:SetText("")
    if Prompt.SetVisibility then
      Prompt:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    return
  end
  TextWidget:SetText("<img id=\"" .. Key .. "\"/>")
  if Prompt.SetVisibility then
    Prompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_BattleTutorialInfo_MoveList:CollapseSkillCombo(SkillButton)
  local Combo = SkillButton and SkillButton.Skills_Combo
  if nil == Combo then
    if not self.SkillComboMissingLogged then
      self.SkillComboMissingLogged = true
      _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_MoveList Skills_Combo nil")
    end
    return
  end
  if Combo.StopAllAnimations then
    Combo:StopAllAnimations()
  end
  if Combo.SetVisibility then
    Combo:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BattleTutorialInfo_MoveList:ApplyMoveTitle(Widget, TitleID, ContentID)
  local Title = Widget and Widget.CharShow_IntroductionTitle
  local TextWidget = Title and Title.Text_Introduction_Sp
  local DescWidget = Widget and Widget.Text_Description
  if not self.MoveTitleLogged then
    self.MoveTitleLogged = true
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo move title widget=%s text=%s desc=%s titleId=%s contentId=%s", tostring(nil ~= Title), tostring(nil ~= TextWidget and nil ~= TextWidget.SetText), tostring(nil ~= DescWidget and nil ~= DescWidget.SetText), tostring(TitleID), tostring(ContentID))
  end
  if TextWidget and TextWidget.SetText then
    TextWidget:SetText(self:GetCommandText(TitleID) or "")
  end
  if DescWidget and DescWidget.SetText then
    DescWidget:SetText(self:GetCommandText(ContentID) or "")
  end
end

function c_UMG_BattleTutorialInfo_MoveList:OnSkillIconLoaded(Texture, Image)
  if nil == Texture or nil == Image then
    return
  end
  Image:SetBrushFromTexture(Texture, true)
end

function c_UMG_BattleTutorialInfo_MoveList:OnRoleAvatarLoaded(Texture, Image)
  if nil == Texture or nil == Image or nil == Image.SetBrushFromTexture then
    return
  end
  Image:SetBrushFromTexture(Texture)
end

function c_UMG_BattleTutorialInfo_MoveList:SetSlotWidgetVisible(Widget, bVisible)
  if nil == Widget or nil == Widget.SetVisibility then
    return
  end
  if bVisible then
    Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BattleTutorialInfo_MoveList:ApplyRoleCornerTag(Item, TagID)
  local Corner = Item and Item.UMG_CornerTag_Common
  if nil == Corner or nil == Corner.SetVisibility then
    return
  end
  local Text = self:GetCommandText(TagID)
  if nil == Text or "" == Text then
    Corner:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  if Corner.Text_CornerTag and Corner.Text_CornerTag.SetText then
    Corner.Text_CornerTag:SetText(Text)
  end
  Corner:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_BattleTutorialInfo_MoveList:ApplyRoleOverrideTag(Item, IconPath)
  local Corner = Item and Item.UMG_CornerTag_Override
  if nil == Corner or nil == Corner.SetVisibility then
    if not self.RoleOverrideMissingLogged then
      self.RoleOverrideMissingLogged = true
      _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_MoveList UMG_CornerTag_Override nil")
    end
    return
  end
  local HasIcon = type(IconPath) == "string" and "" ~= IconPath
  local Image = Corner.Img_Tag
  if not self.RoleOverrideLogged then
    self.RoleOverrideLogged = true
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo role override image=%s path=%s", tostring(nil ~= Image), tostring(IconPath))
  end
  if not HasIcon or nil == Image then
    Corner:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  Corner:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:LoadIcon(IconPath, self, self.OnRoleAvatarLoaded, Image)
end

function c_UMG_BattleTutorialInfo_MoveList:SnapRoleSelectOut(Item)
  local Anim = Item and Item.Select_Out
  if nil == Anim or nil == Item.PlayAnimation or nil == Anim.GetEndTime then
    if not self.RoleSelectOutMissingLogged then
      self.RoleSelectOutMissingLogged = true
      _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_MoveList Select_Out nil")
    end
    return
  end
  if Item.StopAnimation and Item.Select then
    Item:StopAnimation(Item.Select)
  end
  local EndTime = Anim:GetEndTime()
  if type(EndTime) ~= "number" or EndTime <= 0 then
    return
  end
  local StartTime = EndTime - 0.01
  if StartTime < 0 then
    StartTime = EndTime
  end
  Item:PlayAnimation(Anim, StartTime)
end

function c_UMG_BattleTutorialInfo_MoveList:ApplyRoleSelect(Item, SlotIndex, PrevIndex)
  if nil == Item or nil == Item.WBPSetSelect then
    return
  end
  local CurrIndex = self.SelectedCharacterIndex
  if PrevIndex == CurrIndex then
    return
  end
  if SlotIndex == CurrIndex then
    Item:WBPSetSelect(true)
  elseif nil ~= PrevIndex and SlotIndex == PrevIndex then
    Item:WBPSetSelect(false)
  elseif nil == PrevIndex then
    self:SnapRoleSelectOut(Item)
  end
end

function c_UMG_BattleTutorialInfo_MoveList:ApplyRoleAvatar(Avatar, Info, SlotIndex, PrevIndex)
  local Item = Avatar.Character_Item
  self:SetSlotWidgetVisible(Avatar.Img_Empty, false)
  self:SetSlotWidgetVisible(Item, true)
  if nil == Item then
    if not self.RoleItemMissingLogged then
      self.RoleItemMissingLogged = true
      _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_MoveList Character_Item nil")
    end
    return
  end
  if not self.RoleIconLogged then
    self.RoleIconLogged = true
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo role icon slot=%s head=%s path=%s rare=%s tag=%s override=%s", tostring(SlotIndex), tostring(nil ~= Item.Icon_Head), tostring(Info.IconPath), tostring(Info.RareType), tostring(Info.CornerTagID), tostring(Info.OverrideIconPath))
  end
  if Item.WBPSetState and type(Info.RareType) == "number" then
    Item:WBPSetState(Info.RareType)
  end
  self:ApplyRoleCornerTag(Item, Info.CornerTagID)
  self:ApplyRoleOverrideTag(Item, Info.OverrideIconPath)
  self:ApplyRoleSelect(Item, SlotIndex, PrevIndex)
  if Info.IconPath and Info.IconPath ~= "" and Item.Icon_Head then
    self:LoadIcon(Info.IconPath, self, self.OnRoleAvatarLoaded, Item.Icon_Head)
  end
  if nil == self.RoleButtonBinds then
    self.RoleButtonBinds = {}
  end
  local Button = Item.Btn_Select
  if Button and Button.OnClicked and nil == self.RoleButtonBinds[SlotIndex] then
    self.RoleButtonBinds[SlotIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Button.OnClicked, self, self.OnMockRoleClicked, SlotIndex)
  end
end

function c_UMG_BattleTutorialInfo_MoveList:ApplyHeaderElementIcon(IconPath)
  local Icon = self.WidgetBP and self.WidgetBP.Icon_Element
  if nil == Icon then
    if not self.HeaderElementIconMissingLogged then
      self.HeaderElementIconMissingLogged = true
      _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_MoveList Icon_Element nil")
    end
    return
  end
  self:CancelLoadIcon(self, self.OnHeaderElementIconLoaded)
  if type(IconPath) ~= "string" or "" == IconPath then
    self.HeaderElementIconPath = nil
    self:SetSlotWidgetVisible(Icon, false)
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo header element hasIcon=false slot=%s", tostring(self.SelectedCharacterIndex))
    return
  end
  self.HeaderElementIconPath = IconPath
  self:SetSlotWidgetVisible(Icon, true)
  self:LoadIcon(IconPath, self, self.OnHeaderElementIconLoaded, Icon)
  _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo header element slot=%s path=%s", tostring(self.SelectedCharacterIndex), tostring(IconPath))
end

function c_UMG_BattleTutorialInfo_MoveList:OnHeaderElementIconLoaded(Texture, Image)
  if nil == Texture or nil == Image or nil == Image.SetBrushFromTexture then
    return
  end
  if nil == self.HeaderElementIconPath then
    return
  end
  Image:SetBrushFromTexture(Texture)
end

function c_UMG_BattleTutorialInfo_MoveList:ApplyRoleAvatarEmpty(Avatar)
  self:SetSlotWidgetVisible(Avatar.Img_Empty, true)
  self:SetSlotWidgetVisible(Avatar.Character_Item, false)
end

function c_UMG_BattleTutorialInfo_MoveList:ApplyMockRoleIcons(Selected)
  if Selected and type(Selected.Name) == "number" and Selected.Name > 0 then
    self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", Selected.Name)
  elseif Selected then
    self:SetWidgetLuaBindingValue("Text_Name_Text", tostring(Selected.CharacterID))
  end
  self:ApplyHeaderElementIcon(Selected and Selected.ElementIconPath)
  if self.RoleButtonBinds == nil then
    self.RoleButtonBinds = {}
  end
  local PrevIndex = self.LastAppliedCharacterIndex
  for SlotIndex = 1, RoleSlotCount do
    local Avatar = self.WidgetBP and self.WidgetBP["UMG_Character" .. SlotIndex]
    local Info = self.MoveCharacters and self.MoveCharacters[SlotIndex]
    if nil == Avatar then
      if not self.RoleIconMissingLogged then
        self.RoleIconMissingLogged = true
        _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_MoveList UMG_Character nil")
      end
    elseif Info then
      self:ApplyRoleAvatar(Avatar, Info, SlotIndex, PrevIndex)
    else
      self:ApplyRoleAvatarEmpty(Avatar)
    end
  end
  self.LastAppliedCharacterIndex = self.SelectedCharacterIndex
end

function c_UMG_BattleTutorialInfo_MoveList:ClearRoleButtonBinds()
  if self.RoleButtonBinds == nil then
    return
  end
  for SlotIndex, Handle in pairs(self.RoleButtonBinds) do
    if Handle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end
    self.RoleButtonBinds[SlotIndex] = nil
  end
end

function c_UMG_BattleTutorialInfo_MoveList:IsMoveListPageActive()
  local UISystem = self:GetSubModuleSystem("BattleTutorialInfoUISystem")
  local TabIndex = UISystem and UISystem:GetCurrentTab()
  local Config = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local TabInfo = Config and Config.TabList and TabIndex and Config.TabList[TabIndex]
  return nil ~= TabInfo and TabInfo.Page == "MoveList"
end

function c_UMG_BattleTutorialInfo_MoveList:CollectOccupiedRoleSlots()
  local Occupied = {}
  local Characters = self.MoveCharacters
  for SlotIndex = 1, RoleSlotCount do
    if Characters and Characters[SlotIndex] then
      Occupied[#Occupied + 1] = SlotIndex
    end
  end
  return Occupied
end

function c_UMG_BattleTutorialInfo_MoveList:SelectAdjacentRole(Step)
  local Occupied = self:CollectOccupiedRoleSlots()
  local Count = #Occupied
  if Count <= 0 then
    return false
  end
  if 1 == Count then
    return true
  end
  local Curr = self.SelectedCharacterIndex
  local CurrPos = 1
  for Index = 1, Count do
    if Occupied[Index] == Curr then
      CurrPos = Index
      break
    end
  end
  local NextPos = (CurrPos - 1 + Step) % Count + 1
  self:OnMockRoleClicked(nil, Occupied[NextPos])
  return true
end

return c_UMG_BattleTutorialInfo_MoveList
