local M = {}
local Shared = require("Module/CommonSubModule/SubModule_GM/DebugModule/ScenarioPlay/DebugScenarioPlayShared")
local GetCatalog = Shared.GetCatalog
local GetPlayData = Shared.GetPlayData
local GetUIManager = Shared.GetUIManager
local MakeMargin = Shared.MakeMargin
local AddChild = Shared.AddChild
local SetFill = Shared.SetFill
local SetButtonEnabled = Shared.SetButtonEnabled
local SortedKeys = Shared.SortedKeys
local FormatActLabel = Shared.FormatActLabel
local FormatSecLabel = Shared.FormatSecLabel
local ParseLeadingNumber = Shared.ParseLeadingNumber
local TrimSearchText = Shared.TrimSearchText
local EntryMatchesSearch = Shared.EntryMatchesSearch
local GetAdaptiveWidth = Shared.GetAdaptiveWidth
local GetEntryKey = Shared.GetEntryKey
local PREPARE_STATE_IDLE = Shared.PREPARE_STATE_IDLE
local PREPARE_STATE_PREPARING = Shared.PREPARE_STATE_PREPARING
local PREPARE_STATE_READY = Shared.PREPARE_STATE_READY
local UNGROUPED_LABEL = Shared.UNGROUPED_LABEL
local NONE_TYPE_ID = Shared.NONE_TYPE_ID
local UNKNOWN_TYPE_LABEL = Shared.UNKNOWN_TYPE_LABEL
local CHAPTER_TYPE_BASE = Shared.CHAPTER_TYPE_BASE
local CHAPTER_UNGROUPED_TYPE_ID = Shared.CHAPTER_UNGROUPED_TYPE_ID
local STORY_CHAPTER_MAX = Shared.STORY_CHAPTER_MAX
local HYDRATE_BATCH = Shared.HYDRATE_BATCH
local PLAY_TYPE_ORDER = Shared.PLAY_TYPE_ORDER
local COLOR_TAB_NORMAL = Shared.COLOR_TAB_NORMAL
local COLOR_TAB_SELECTED = Shared.COLOR_TAB_SELECTED
local COLOR_ACTION_NORMAL = Shared.COLOR_ACTION_NORMAL
local COLOR_ACTION_PREPARING = Shared.COLOR_ACTION_PREPARING
local COLOR_ACTION_READY = Shared.COLOR_ACTION_READY
local FILTER_BUTTON_MIN_WIDTH = Shared.FILTER_BUTTON_MIN_WIDTH
local FILTER_BUTTON_HEIGHT = Shared.FILTER_BUTTON_HEIGHT
local ACTION_BUTTON_WIDTH = Shared.ACTION_BUTTON_WIDTH
local SEARCH_CLEAR_WIDTH = Shared.SEARCH_CLEAR_WIDTH
local FILTER_OPTION_MIN_WIDTH = Shared.FILTER_OPTION_MIN_WIDTH
local FILTER_OPTION_ROW_BUDGET = Shared.FILTER_OPTION_ROW_BUDGET

function M:BuildCatalog()
  self.Entries = GetPlayData() or {}
  self.CatalogCount = #self.Entries
  self.MainTaskChapterSet = nil
  if nil == self.PrepareState then
    self.PrepareState = PREPARE_STATE_IDLE
  end
  _SP.Logger.Log(string.format("DebugScenarioPlay:BuildCatalog count=%s source=%s", tostring(self.CatalogCount), tostring(GetCatalog().GetSource())))
end

function M:GetMainTaskTypeId()
  local Enum = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig
  local TaskType = Enum and Enum.GameTaskType
  return tonumber(TaskType and TaskType.MainTask) or 1
end

function M:IsMainTaskType(TypeId)
  TypeId = tonumber(TypeId)
  return nil ~= TypeId and TypeId == self:GetMainTaskTypeId()
end

function M:IsCatalogReady()
  return GetCatalog().IsHydrated()
end

function M:GetCatalogHydrateText()
  local Ready, Total = GetCatalog().GetHydrateProgress()
  return string.format("\230\173\163\229\156\168\229\138\160\232\189\189\229\185\149\232\138\130 %d/%d", tonumber(Ready) or 0, tonumber(Total) or 0)
end

function M:StartCatalogHydrate()
  if self:IsCatalogReady() then
    return
  end
  if self.CatalogHydrateTickHandle ~= nil then
    return
  end
  if nil == _SP.LuaCoreTicker or nil == _SP.LuaCoreTicker.RegisterLuaCoreTick_Global then
    GetCatalog().HydrateBatch(self.CatalogCount or 0)
    self:OnCatalogHydrateFinished()
    return
  end
  self.CatalogHydrateTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_Global(self, self.OnCatalogHydrateTick)
  if self.CatalogHydrateTickHandle == nil then
    GetCatalog().HydrateBatch(self.CatalogCount or 0)
    self:OnCatalogHydrateFinished()
  end
end

function M:StopCatalogHydrateTick()
  if self.CatalogHydrateTickHandle and _SP.LuaCoreTicker and _SP.LuaCoreTicker.UnRegisterLuaCoreTick_Global then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self.CatalogHydrateTickHandle)
  end
  self.CatalogHydrateTickHandle = nil
end

function M:OnCatalogHydrateTick()
  if GetCatalog().HydrateBatch(HYDRATE_BATCH) then
    self:StopCatalogHydrateTick()
    self:OnCatalogHydrateFinished()
    return
  end
  self:RefreshStatus()
end

function M:OnCatalogHydrateFinished()
  self.MainTaskChapterSet = nil
  local Ready, Total = GetCatalog().GetHydrateProgress()
  _SP.Logger.Log(string.format("[DebugScenarioPlay] \229\185\149\232\138\130\229\138\160\232\189\189\229\174\140\230\136\144 %d/%d", tonumber(Ready) or 0, tonumber(Total) or 0))
  if nil == self.RootWidget then
    return
  end
  self:ValidateSelection()
  self:RefreshFilterButtons()
  local UIManager = GetUIManager()
  if UIManager then
    self:RebuildList(UIManager)
  end
end

function M:GetEntryChapterNum(Entry)
  if nil == Entry or Entry.GraphReady ~= true then
    return nil
  end
  local Num = tonumber(Entry.ChapterNum)
  if nil ~= Num then
    return Num
  end
  local Text = Entry.Chapter
  if "\229\186\143\231\171\160" == Text then
    return 0
  end
  local FromName = tonumber(string.match(tostring(Text or ""), "^Chapter(%d+)$"))
  if nil ~= FromName then
    return FromName
  end
  return 0
end

function M:IsStoryChapter(ChapterNum)
  ChapterNum = tonumber(ChapterNum)
  return nil ~= ChapterNum and ChapterNum >= 0 and ChapterNum <= STORY_CHAPTER_MAX
end

function M:ShouldFoldChapterIntoMain(ChapterNum)
  ChapterNum = tonumber(ChapterNum)
  if nil == ChapterNum then
    return false
  end
  if self:IsStoryChapter(ChapterNum) then
    return true
  end
  return self:GetMainTaskChapterSet()[ChapterNum] == true
end

function M:GetChapterTypeId(ChapterNum)
  ChapterNum = tonumber(ChapterNum)
  if nil == ChapterNum then
    return CHAPTER_UNGROUPED_TYPE_ID
  end
  return CHAPTER_TYPE_BASE - ChapterNum
end

function M:IsChapterTypeId(TypeId)
  TypeId = tonumber(TypeId)
  return nil ~= TypeId and TypeId < 0
end

function M:FormatChapterTypeLabel(TypeId)
  TypeId = tonumber(TypeId)
  if TypeId == CHAPTER_UNGROUPED_TYPE_ID then
    return UNGROUPED_LABEL
  end
  local Chapter = CHAPTER_TYPE_BASE - TypeId
  if 0 == Chapter then
    return "\229\186\143\231\171\160"
  end
  return string.format("Chapter%03d", Chapter)
end

function M:HasResolvedType(TypeId)
  TypeId = tonumber(TypeId)
  if nil == TypeId or TypeId == NONE_TYPE_ID then
    return false
  end
  if self:IsMainTaskType(TypeId) then
    return true
  end
  return nil ~= self:ResolveTypeLangName(TypeId)
end

function M:GetMainTaskChapterSet()
  if self.MainTaskChapterSet ~= nil then
    return self.MainTaskChapterSet
  end
  local Set = {}
  for i = 1, #(self.Entries or {}) do
    local Entry = self.Entries[i]
    if self:IsMainTaskType(tonumber(Entry and Entry.TypeId)) then
      local Chapter = self:GetEntryChapterNum(Entry)
      if nil ~= Chapter then
        Set[Chapter] = true
      end
      if nil ~= Entry.Act then
        Set[Entry.Act] = true
      end
    end
  end
  self.MainTaskChapterSet = Set
  return Set
end

function M:GetEntryTypeId(Entry)
  local TypeId = Entry and tonumber(Entry.TypeId)
  if self:HasResolvedType(TypeId) then
    return TypeId
  end
  local Chapter = self:GetEntryChapterNum(Entry)
  if self:ShouldFoldChapterIntoMain(Chapter) then
    return self:GetMainTaskTypeId()
  end
  return self:GetChapterTypeId(Chapter)
end

function M:GetEntryAct(Entry)
  if nil == Entry then
    return nil
  end
  if nil ~= Entry.Act then
    return Entry.Act
  end
  if self:GetEntryTypeId(Entry) == self:GetMainTaskTypeId() then
    return self:GetEntryChapterNum(Entry)
  end
  return nil
end

function M:ResolveTypeLangName(TypeId)
  TypeId = tonumber(TypeId)
  if nil == TypeId then
    return nil
  end
  local TypeTable = self:GetDataTable("C_TaskTypeUITable")
  local Row = TypeTable and TypeTable[TypeId]
  local LangId = Row and tonumber(Row.task_type_name)
  if nil == LangId or 0 == LangId then
    return nil
  end
  local Manager = _SP.MultiLanguageManager
  if nil == Manager or nil == Manager.GetLanguageTransData then
    return nil
  end
  local Text = Manager:GetLanguageTransData(LangId)
  if nil == Text or "" == Text or Text == tostring(LangId) then
    return nil
  end
  return Text
end

function M:GetTypeLabel(TypeId)
  TypeId = tonumber(TypeId)
  if nil == TypeId then
    return UNKNOWN_TYPE_LABEL
  end
  if self:IsChapterTypeId(TypeId) then
    return self:FormatChapterTypeLabel(TypeId)
  end
  if TypeId == NONE_TYPE_ID then
    return UNKNOWN_TYPE_LABEL
  end
  return self:ResolveTypeLangName(TypeId) or UNKNOWN_TYPE_LABEL
end

function M:GetTypeFilterKeys()
  if not self:IsCatalogReady() then
    local Seen = {}
    for i = 1, #(self.Entries or {}) do
      local TypeId = tonumber(self.Entries[i] and self.Entries[i].TypeId)
      if self:HasResolvedType(TypeId) then
        Seen[TypeId] = true
      end
    end
    local TypeKeys = {}
    for TypeId in pairs(Seen) do
      TypeKeys[#TypeKeys + 1] = TypeId
    end
    table.sort(TypeKeys)
    return TypeKeys
  end
  local Seen = {}
  for i = 1, #(self.Entries or {}) do
    Seen[self:GetEntryTypeId(self.Entries[i])] = true
  end
  local TypeKeys = {}
  local ChapterKeys = {}
  for TypeId in pairs(Seen) do
    if self:IsChapterTypeId(TypeId) then
      local Chapter = TypeId == CHAPTER_UNGROUPED_TYPE_ID and 0 or CHAPTER_TYPE_BASE - TypeId
      if not self:ShouldFoldChapterIntoMain(Chapter) then
        ChapterKeys[#ChapterKeys + 1] = TypeId
      end
    else
      TypeKeys[#TypeKeys + 1] = TypeId
    end
  end
  table.sort(TypeKeys)
  table.sort(ChapterKeys, function(Left, Right)
    if Left == CHAPTER_UNGROUPED_TYPE_ID then
      return false
    end
    if Right == CHAPTER_UNGROUPED_TYPE_ID then
      return true
    end
    return Right < Left
  end)
  for i = 1, #ChapterKeys do
    TypeKeys[#TypeKeys + 1] = ChapterKeys[i]
  end
  return TypeKeys
end

function M:GetTypedEntries()
  local List = {}
  local TypeId = tonumber(self.SelectedTypeId)
  if nil == TypeId then
    return List
  end
  for i = 1, #(self.Entries or {}) do
    local Entry = self.Entries[i]
    if self:GetEntryTypeId(Entry) == TypeId then
      List[#List + 1] = Entry
    end
  end
  return List
end

function M:GetMainActKeys()
  local Map = {}
  local bUngrouped = false
  local List = self:GetTypedEntries()
  for i = 1, #List do
    local Act = self:GetEntryAct(List[i])
    if nil ~= Act then
      Map[Act] = true
    else
      bUngrouped = true
    end
  end
  local Keys = SortedKeys(Map)
  if bUngrouped then
    Keys[#Keys + 1] = UNGROUPED_LABEL
  end
  return Keys
end

function M:GetMainSecKeys(Act)
  if Act == UNGROUPED_LABEL then
    return {UNGROUPED_LABEL}
  end
  local Map = {}
  local bUngrouped = false
  local List = self:GetTypedEntries()
  for i = 1, #List do
    if self:GetEntryAct(List[i]) == Act then
      if List[i].Section ~= nil then
        Map[List[i].Section] = true
      else
        bUngrouped = true
      end
    end
  end
  local Keys = SortedKeys(Map)
  if bUngrouped then
    Keys[#Keys + 1] = UNGROUPED_LABEL
  end
  return Keys
end

function M:HasParentFilters()
  return self.SelectedTypeId ~= nil and nil ~= self.SelectedAct and nil ~= self.SelectedSce
end

function M:CopyTaskInfo(Raw)
  local Info = {}
  if nil == Raw then
    return Info
  end
  for Key, Value in pairs(Raw) do
    Info[Key] = Value
  end
  return Info
end

function M:GetPlayInfo(Entry, bLog)
  local Info = self:CopyTaskInfo(self:GetTaskInfo(Entry and Entry.Id))
  Info = self:FillMapDefaultPos(Info, not bLog)
  if bLog then
    self:LogConsole(self:FormatPlayLocateLog(Entry, Info))
  end
  return Info
end

function M:HasSearchText()
  return TrimSearchText(self.SearchText) ~= ""
end

function M:CanShowEntries()
  return self:HasSearchText() or self:HasParentFilters()
end

function M:GetVisibleEntries()
  if not self:CanShowEntries() then
    return {}
  end
  local Keyword = TrimSearchText(self.SearchText)
  local bSearch = "" ~= Keyword
  local Source
  if bSearch and self.SelectedTypeId == nil then
    Source = self.Entries or {}
  else
    Source = self:GetTypedEntries()
  end
  local Result = {}
  for i = 1, #Source do
    local Entry = Source[i]
    if bSearch then
      if EntryMatchesSearch(Entry, Keyword) then
        Result[#Result + 1] = Entry
      end
    elseif self.SelectedAct == UNGROUPED_LABEL then
      if nil == self:GetEntryAct(Entry) then
        Result[#Result + 1] = Entry
      end
    elseif self.SelectedSce == UNGROUPED_LABEL then
      if self:GetEntryAct(Entry) == self.SelectedAct and nil == Entry.Section then
        Result[#Result + 1] = Entry
      end
    elseif self:GetEntryAct(Entry) == self.SelectedAct and Entry.Section == self.SelectedSce then
      Result[#Result + 1] = Entry
    end
  end
  table.sort(Result, function(Left, Right)
    local LeftOrder = PLAY_TYPE_ORDER[Left.PlayType] or 9
    local RightOrder = PLAY_TYPE_ORDER[Right.PlayType] or 9
    if LeftOrder ~= RightOrder then
      return LeftOrder < RightOrder
    end
    return (Left.Id or 0) < (Right.Id or 0)
  end)
  return Result
end

function M:ValidateSelection()
  if not self:IsCatalogReady() and self:IsChapterTypeId(self.SelectedTypeId) then
    if not self:CanShowEntries() then
      self.SelectedEntry = nil
      self:ResetPrepareState()
    end
    return
  end
  local TypeValid = false
  local TypeKeys = self:GetTypeFilterKeys()
  for i = 1, #TypeKeys do
    if TypeKeys[i] == self.SelectedTypeId then
      TypeValid = true
      break
    end
  end
  if not TypeValid then
    self.SelectedTypeId = nil
    self.SelectedAct = nil
    self.SelectedSce = nil
  else
    local ActValid = false
    local Acts = self:GetMainActKeys()
    for i = 1, #Acts do
      if Acts[i] == self.SelectedAct then
        ActValid = true
        break
      end
    end
    if not ActValid then
      self.SelectedAct = nil
      self.SelectedSce = nil
    else
      local SceValid = false
      local Sces = self:GetMainSecKeys(self.SelectedAct)
      for i = 1, #Sces do
        if Sces[i] == self.SelectedSce then
          SceValid = true
          break
        end
      end
      if not SceValid then
        self.SelectedSce = nil
      end
    end
  end
  if not self:CanShowEntries() then
    self.SelectedEntry = nil
    self:ResetPrepareState()
    return
  end
  local TargetId = not self.SelectedEntryId and self.SelectedEntry and self.SelectedEntry.Id
  if nil == TargetId then
    self.SelectedEntry = nil
    return
  end
  local Visible = self:GetVisibleEntries()
  for i = 1, #Visible do
    if Visible[i].Id == TargetId then
      self.SelectedEntry = Visible[i]
      self.SelectedEntryId = TargetId
      return
    end
  end
  self:ClearSelectedEntry()
  self:ResetPrepareState()
end

function M:ClearSelectedEntry()
  self.SelectedEntry = nil
  self.SelectedEntryId = nil
end

function M:CreateSizedButton(UIManager, MinWidth, Label, Callback, Color)
  local SizeBox = UIManager:CreateUWidgetByType("sizebox")
  local Width = GetAdaptiveWidth(Label, MinWidth)
  if SizeBox then
    SizeBox:SetWidthOverride(Width)
    SizeBox:SetHeightOverride(FILTER_BUTTON_HEIGHT)
    if SizeBox.SetMinDesiredWidth then
      SizeBox:SetMinDesiredWidth(Width)
    end
    if SizeBox.SetMaxDesiredWidth then
      SizeBox:SetMaxDesiredWidth(Width)
    end
  end
  local Button, TextWidget = self:CreateButton(UIManager, Label, Callback, self.FilterBindIDs, Color, false)
  AddChild(SizeBox, Button)
  return SizeBox, Button, TextWidget
end

function M:CreateFilterButton(UIManager, Key, Label, bSelected)
  local Color = bSelected and COLOR_TAB_SELECTED or COLOR_TAB_NORMAL
  local SizeBox, Button, TextWidget = self:CreateSizedButton(UIManager, FILTER_BUTTON_MIN_WIDTH, Label, function()
    self:ToggleFilterMenu(Key)
  end, Color)
  return SizeBox, TextWidget, Button
end

function M:GetSearchEdit()
  local Root = self.SearchInput
  if nil == Root then
    return nil
  end
  return Root.EditableText_Para or Root
end

function M:ReadSearchText()
  local Edit = self:GetSearchEdit()
  if Edit and Edit.GetText then
    return TrimSearchText(Edit:GetText())
  end
  return TrimSearchText(self.SearchText)
end

function M:CreateSearchRow(UIManager, Root)
  self:UnbindDelegates(self.SearchBindIDs)
  self.SearchBindIDs = {}
  local SearchRow = UIManager:CreateUWidgetByType("horizontalbox")
  AddChild(Root, SearchRow, MakeMargin(0, 0, 0, 8))
  self.SearchRow = SearchRow
  local InputRoot = UIManager:CreateUWidgetByType("input")
  if nil == InputRoot then
    _SP.Logger.LogWarn("DebugScenarioPlay:CreateSearchRow input widget is nil")
    return
  end
  self.SearchInput = InputRoot
  local Edit = InputRoot.EditableText_Para or InputRoot
  self.SearchEdit = Edit
  if Edit then
    if Edit.SetHintText then
      Edit:SetHintText("\230\144\156\231\180\162 ID / \229\144\141\231\167\176\239\188\140\229\143\175\228\184\141\233\128\137\231\177\187\229\158\139\229\185\149\232\138\130")
    end
    if Edit.SetText then
      Edit:SetText(self.SearchText or "")
    end
    if Edit.Font then
      Edit.Font.Size = 24
    elseif Edit.GetFont and Edit.SetFont then
      local FontStyle = Edit:GetFont()
      if FontStyle then
        FontStyle.Size = 24
        Edit:SetFont(FontStyle)
      end
    end
    if Edit.OnTextChanged then
      self.SearchBindIDs[#self.SearchBindIDs + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Edit.OnTextChanged, self, self.OnSearchTextChanged)
    end
    if Edit.OnTextCommitted then
      self.SearchBindIDs[#self.SearchBindIDs + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Edit.OnTextCommitted, self, self.OnSearchTextChanged)
    end
  end
  local InputSlot = AddChild(SearchRow, InputRoot, MakeMargin(0, 0, 12, 0))
  SetFill(InputSlot)
  if InputRoot and InputRoot.SizeBox then
    InputRoot.SizeBox:SetHeightOverride(FILTER_BUTTON_HEIGHT)
  end
  local ClearBox = self:CreateSizedButton(UIManager, SEARCH_CLEAR_WIDTH, "\230\184\133\231\169\186", function()
    self:ClearSearch()
  end, COLOR_TAB_NORMAL)
  AddChild(SearchRow, ClearBox)
end

function M:OnSearchTextChanged()
  local NewText = self:ReadSearchText()
  if NewText == TrimSearchText(self.SearchText) then
    return
  end
  self.SearchText = NewText
  local OldKey = GetEntryKey(self.SelectedEntry)
  self:ValidateSelection()
  local UIManager = GetUIManager()
  if UIManager then
    self:RebuildList(UIManager)
  end
  if GetEntryKey(self.SelectedEntry) ~= OldKey then
    self:RefreshFilterButtons()
  end
end

function M:ClearSearch()
  self.SearchText = ""
  local Edit = self:GetSearchEdit()
  if Edit and Edit.SetText then
    Edit:SetText("")
  end
  self:ValidateSelection()
  self:RefreshFilterButtons()
  local UIManager = GetUIManager()
  if UIManager then
    self:RebuildList(UIManager)
  end
end

function M:ResetFilters()
  self:CloseFilterMenu()
  self.SelectedTypeId = nil
  self.SelectedAct = nil
  self.SelectedSce = nil
  self:ClearSelectedEntry()
  self.SearchText = ""
  self:ResetPrepareState()
  local Edit = self:GetSearchEdit()
  if Edit and Edit.SetText then
    Edit:SetText("")
  end
  self:RefreshFilterButtons()
  local UIManager = GetUIManager()
  if UIManager then
    self:RebuildList(UIManager)
  end
end

function M:RebuildFilterRow(UIManager, FilterRow)
  if nil == FilterRow then
    return
  end
  self:UnbindDelegates(self.FilterBindIDs)
  self.FilterBindIDs = {}
  FilterRow:ClearChildren()
  self.PrepareButton = nil
  self.PrepareButtonText = nil
  self.LoadButton = nil
  self.LoadButtonText = nil
  local TypeButton, TypeText = self:CreateFilterButton(UIManager, "TaskType", self:GetTypeButtonLabel(), nil ~= self.SelectedTypeId)
  AddChild(FilterRow, TypeButton, MakeMargin(0, 0, 12, 0))
  self.TaskTypeButtonText = TypeText
  local ActButton, ActText = self:CreateFilterButton(UIManager, "Act", self:GetActButtonLabel(), nil ~= self.SelectedAct)
  AddChild(FilterRow, ActButton, MakeMargin(0, 0, 12, 0))
  self.ActButtonText = ActText
  local SceButton, SceText = self:CreateFilterButton(UIManager, "Sce", self:GetSceButtonLabel(), nil ~= self.SelectedSce)
  AddChild(FilterRow, SceButton, MakeMargin(0, 0, 12, 0))
  self.SceButtonText = SceText
  self.ChapterButtonText = nil
  local ResetBox = self:CreateSizedButton(UIManager, SEARCH_CLEAR_WIDTH, "\233\135\141\231\189\174", function()
    self:ResetFilters()
  end, COLOR_TAB_NORMAL)
  AddChild(FilterRow, ResetBox, MakeMargin(0, 0, 12, 0))
  local Spacer = UIManager:CreateUWidgetByType("sizebox")
  local SpacerSlot = AddChild(FilterRow, Spacer)
  SetFill(SpacerSlot)
  self:AddActionButtons(UIManager, FilterRow)
end

function M:AddActionButtons(UIManager, FilterRow)
  if self.SelectedEntry ~= nil then
    local PrepareLabel = "\230\188\148\229\135\186\229\135\134\229\164\135"
    local PrepareColor = COLOR_ACTION_NORMAL
    if self.PrepareState == PREPARE_STATE_PREPARING then
      PrepareLabel = "\230\173\163\229\156\168\229\135\134\229\164\135..."
      PrepareColor = COLOR_ACTION_PREPARING
    elseif self.PrepareState == PREPARE_STATE_READY then
      PrepareLabel = "\229\135\134\229\164\135\229\174\140\230\136\144"
      PrepareColor = COLOR_ACTION_READY
    end
    local PrepareBox, PrepareButton, PrepareText = self:CreateSizedButton(UIManager, ACTION_BUTTON_WIDTH, PrepareLabel, function()
      self:OnPrepareClicked()
    end, PrepareColor)
    AddChild(FilterRow, PrepareBox, MakeMargin(0, 0, 8, 0))
    self.PrepareButton = PrepareButton
    self.PrepareButtonText = PrepareText
    SetButtonEnabled(PrepareButton, self.PrepareState ~= PREPARE_STATE_PREPARING)
    local LoadBox, LoadButton, LoadText = self:CreateSizedButton(UIManager, ACTION_BUTTON_WIDTH, "\230\188\148\229\135\186\229\138\160\232\189\189", function()
      self:OnLoadClicked()
    end, COLOR_ACTION_NORMAL)
    AddChild(FilterRow, LoadBox, MakeMargin(0, 0, 0, 0))
    self.LoadButton = LoadButton
    self.LoadButtonText = LoadText
    SetButtonEnabled(LoadButton, self.PrepareState == PREPARE_STATE_READY)
  else
    self.PrepareButton = nil
    self.PrepareButtonText = nil
    self.LoadButton = nil
    self.LoadButtonText = nil
  end
end

function M:GetActButtonLabel()
  if self.SelectedAct == nil then
    return "\231\172\172\229\135\160\229\185\149 \226\150\188"
  end
  return FormatActLabel(self.SelectedAct) .. " \226\150\188"
end

function M:GetSceButtonLabel()
  if self.SelectedSce == nil then
    return "\231\172\172\229\135\160\232\138\130 \226\150\188"
  end
  return FormatSecLabel(self.SelectedSce) .. " \226\150\188"
end

function M:GetTypeButtonLabel()
  if self.SelectedTypeId == nil then
    return "\231\177\187\229\158\139 \226\150\188"
  end
  return self:GetTypeLabel(self.SelectedTypeId) .. " \226\150\188"
end

function M:RefreshFilterButtons()
  local UIManager = GetUIManager()
  if UIManager and self.FilterRow then
    self:RebuildFilterRow(UIManager, self.FilterRow)
  end
end

function M:GetFilterOptions(Key)
  local Options = {}
  if "Act" == Key then
    local Keys = self:GetMainActKeys()
    for i = 1, #Keys do
      Options[#Options + 1] = FormatActLabel(Keys[i])
    end
  elseif "Sce" == Key then
    local Keys = self:GetMainSecKeys(self.SelectedAct)
    for i = 1, #Keys do
      Options[#Options + 1] = FormatSecLabel(Keys[i])
    end
  elseif "TaskType" == Key then
    local Keys = self:GetTypeFilterKeys()
    for i = 1, #Keys do
      Options[#Options + 1] = self:GetTypeLabel(Keys[i])
    end
  end
  return Options
end

function M:CloseFilterMenu()
  self.OpenFilterKey = nil
  self:UnbindDelegates(self.FilterMenuBindIDs)
  self.FilterMenuBindIDs = {}
  if self.FilterMenuScroll then
    self.FilterMenuScroll:ClearChildren()
  end
  if self.FilterMenuBox then
    self.FilterMenuBox:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function M:ToggleFilterMenu(Key)
  if self.OpenFilterKey == Key then
    self:CloseFilterMenu()
    return
  end
  local UIManager = GetUIManager()
  if nil == UIManager or nil == self.FilterMenuScroll or nil == self.FilterMenuBox then
    return
  end
  self:UnbindDelegates(self.FilterMenuBindIDs)
  self.FilterMenuBindIDs = {}
  self.OpenFilterKey = Key
  self.FilterMenuBox:SetVisibility(UE.ESlateVisibility.Visible)
  self.FilterMenuScroll:ClearChildren()
  if not self:IsCatalogReady() then
    AddChild(self.FilterMenuScroll, self:CreateText(UIManager, self:GetCatalogHydrateText(), 24))
    return
  end
  local Options = self:GetFilterOptions(Key)
  if 0 == #Options then
    AddChild(self.FilterMenuScroll, self:CreateText(UIManager, "\230\178\161\230\156\137\229\143\175\233\128\137\233\161\185\231\155\174", 24))
    return
  end
  local Row
  local UsedWidth = 0
  for i = 1, #Options do
    local Option = Options[i]
    local Width = GetAdaptiveWidth(Option, FILTER_OPTION_MIN_WIDTH)
    local bNewRow = nil == Row or UsedWidth + Width + 12 > FILTER_OPTION_ROW_BUDGET
    if bNewRow then
      Row = UIManager:CreateUWidgetByType("horizontalbox")
      AddChild(self.FilterMenuScroll, Row, MakeMargin(0, 0, 0, 10))
      UsedWidth = 0
    end
    local OptionBox = UIManager:CreateUWidgetByType("sizebox")
    if OptionBox then
      OptionBox:SetWidthOverride(Width)
      OptionBox:SetHeightOverride(FILTER_BUTTON_HEIGHT)
      if OptionBox.SetMinDesiredWidth then
        OptionBox:SetMinDesiredWidth(Width)
      end
    end
    local OptionButton = self:CreateButton(UIManager, Option, function()
      self:OnFilterOptionClicked(Key, Option)
    end, self.FilterMenuBindIDs, COLOR_TAB_NORMAL, false)
    AddChild(OptionBox, OptionButton)
    AddChild(Row, OptionBox, MakeMargin(0, 0, 12, 0))
    UsedWidth = UsedWidth + Width + 12
  end
end

function M:OnTypeClicked(TypeId)
  if self.SelectedTypeId == TypeId then
    return
  end
  self:CloseFilterMenu()
  self.SelectedTypeId = TypeId
  self.SelectedAct = nil
  self.SelectedSce = nil
  self:ClearSelectedEntry()
  self:ResetPrepareState()
  self:ValidateSelection()
  self:RefreshFilterButtons()
  local UIManager = GetUIManager()
  if UIManager then
    self:RebuildList(UIManager)
  end
end

function M:OnFilterOptionClicked(Key, Option)
  self:CloseFilterMenu()
  if "Act" == Key then
    if Option == UNGROUPED_LABEL then
      self.SelectedAct = UNGROUPED_LABEL
      self.SelectedSce = UNGROUPED_LABEL
    elseif "\229\186\143\231\171\160" == Option then
      self.SelectedAct = 0
      self.SelectedSce = nil
    else
      self.SelectedAct = ParseLeadingNumber(Option)
      self.SelectedSce = nil
    end
    self:ClearSelectedEntry()
    self:ResetPrepareState()
  elseif "Sce" == Key then
    if Option == UNGROUPED_LABEL then
      self.SelectedSce = UNGROUPED_LABEL
    else
      self.SelectedSce = ParseLeadingNumber(Option)
    end
    self:ClearSelectedEntry()
    self:ResetPrepareState()
  elseif "TaskType" == Key then
    local TypeId
    local Keys = self:GetTypeFilterKeys()
    for i = 1, #Keys do
      if self:GetTypeLabel(Keys[i]) == Option then
        TypeId = Keys[i]
        break
      end
    end
    if TypeId ~= self.SelectedTypeId then
      self.SelectedTypeId = TypeId
      self.SelectedAct = nil
      self.SelectedSce = nil
      self:ClearSelectedEntry()
      self:ResetPrepareState()
    end
  end
  self:ValidateSelection()
  self:RefreshFilterButtons()
  local UIManager = GetUIManager()
  if UIManager then
    self:RebuildList(UIManager)
  end
end

return M
