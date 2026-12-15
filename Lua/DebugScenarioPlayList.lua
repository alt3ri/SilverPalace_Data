local M = {}
local Shared = require("Module/CommonSubModule/SubModule_GM/DebugModule/ScenarioPlay/DebugScenarioPlayShared")
local GetCatalog = Shared.GetCatalog
local MakeMargin = Shared.MakeMargin
local AddChild = Shared.AddChild
local SetFill = Shared.SetFill
local SetButtonColor = Shared.SetButtonColor
local FormatActLabel = Shared.FormatActLabel
local FormatSecLabel = Shared.FormatSecLabel
local CountChars = Shared.CountChars
local GetEntryKey = Shared.GetEntryKey
local FormatEntryLog = Shared.FormatEntryLog
local HasValidPos = Shared.HasValidPos
local INFO_COLUMNS = Shared.INFO_COLUMNS
local INFO_CELL_HEIGHT = Shared.INFO_CELL_HEIGHT
local COLOR_ENTRY_NORMAL = Shared.COLOR_ENTRY_NORMAL
local COLOR_ENTRY_SELECTED = Shared.COLOR_ENTRY_SELECTED

function M:FormatEntryTitle(Entry, bSelected)
  if nil == Entry then
    return ""
  end
  local Prefix = bSelected and "\226\150\186 " or ""
  local Name = Entry.Name
  if nil ~= Name and "" ~= Name and Name ~= tostring(Entry.Id) then
    return string.format("%s[%s] %s  %s", Prefix, Entry.PlayType or "?", tostring(Entry.Id), Name)
  end
  return string.format("%s[%s] %s", Prefix, Entry.PlayType or "?", tostring(Entry.Id))
end

function M:FormatEntryInfo(Entry)
  if nil == Entry then
    return ""
  end
  local Parts = {}
  local Info = self:GetPlayInfo(Entry)
  if self:HasSearchText() then
    Parts[#Parts + 1] = self:GetTypeLabel(self:GetEntryTypeId(Entry))
    if nil ~= Entry.Act then
      Parts[#Parts + 1] = FormatActLabel(Entry.Act) .. FormatSecLabel(Entry.Section or 0)
    elseif Entry.Chapter and "" ~= Entry.Chapter then
      Parts[#Parts + 1] = Entry.Chapter
    end
  end
  if Info and Info.JumpMap then
    Parts[#Parts + 1] = tostring(Info.JumpMap) .. self:FormatMapSource(Info.MapSource)
  else
    Parts[#Parts + 1] = "\230\151\160\229\175\185\229\186\148\229\156\176\229\155\190"
  end
  if HasValidPos(Info and Info.X, Info and Info.Y, Info and Info.Z) then
    local Coord = string.format("%.0f,%.0f,%.0f", Info.X, Info.Y, Info.Z)
    Coord = Coord .. self:FormatPosSource(Info.PosSource)
    Coord = Coord .. self:FormatPosRange(Info)
    if Info.Yaw and 0 ~= tonumber(Info.Yaw) then
      Coord = Coord .. string.format("  yaw%.0f", Info.Yaw)
    end
    Parts[#Parts + 1] = Coord
  else
    Parts[#Parts + 1] = "\230\151\160\229\157\144\230\160\135"
  end
  if Entry.TOD and "" ~= Entry.TOD then
    Parts[#Parts + 1] = Entry.TOD
  end
  if Entry.Level and "" ~= Entry.Level then
    Parts[#Parts + 1] = Entry.Level
  end
  if Entry.Coord and "" ~= Entry.Coord then
    Parts[#Parts + 1] = Entry.Coord
  end
  if Entry.Note and "" ~= Entry.Note then
    Parts[#Parts + 1] = Entry.Note
  end
  if 0 == #Parts then
    return string.format("\229\137\167\230\131\133ID %s", tostring(Entry.Id))
  end
  return table.concat(Parts, "  |  ")
end

function M:IsSelected(Entry)
  return nil ~= Entry and nil ~= self.SelectedEntry and GetEntryKey(Entry) == GetEntryKey(self.SelectedEntry)
end

function M:ApplyEntryVisual(Entry, bSelected)
  if nil == Entry then
    return
  end
  local Widget = self.SelectWidgets and self.SelectWidgets[GetEntryKey(Entry)]
  if nil == Widget then
    return
  end
  if Widget.Text then
    Widget.Text:SetText(self:FormatEntryTitle(Entry, bSelected))
  end
  SetButtonColor(Widget.Button, bSelected and COLOR_ENTRY_SELECTED or COLOR_ENTRY_NORMAL)
end

function M:SelectEntry(Entry)
  local Old = self.SelectedEntry
  local OldKey = GetEntryKey(Old)
  local NewKey = GetEntryKey(Entry)
  if OldKey ~= NewKey then
    self:ResetPrepareState()
    if self.StopPlayingScenario then
      self:StopPlayingScenario()
    end
    if Entry then
      GetCatalog().HydrateEntry(Entry.Id)
      self:LogConsole(string.format("[DebugScenarioPlay] \233\128\137\230\139\169\230\188\148\229\135\186: %s", FormatEntryLog(Entry)))
      self:GetPlayInfo(Entry, true)
    end
  end
  self.SelectedEntry = Entry
  self.SelectedEntryId = Entry and Entry.Id or nil
  if Old then
    self:ApplyEntryVisual(Old, false)
  end
  if Entry then
    self:ApplyEntryVisual(Entry, true)
  end
  self:RefreshFilterButtons()
  self:RefreshStatus()
end

function M:RebuildList(UIManager)
  self:UnbindDelegates(self.MovieBindIDs)
  self.MovieBindIDs = {}
  self.SelectLabels = {}
  self.SelectWidgets = {}
  if self.VideoScroll == nil then
    return
  end
  self.VideoScroll:ClearChildren()
  if not self:IsCatalogReady() and not self:HasSearchText() then
    self:RefreshStatus()
    return
  end
  if not self:CanShowEntries() then
    self:RefreshStatus()
    return
  end
  local Entries = self:GetVisibleEntries()
  if 0 == #Entries then
    local EmptyHint = self:HasSearchText() and "\230\178\161\230\156\137\229\140\185\233\133\141\231\154\132\230\188\148\229\135\186" or "\232\191\153\228\184\128\232\138\130\230\178\161\230\156\137\229\156\186\230\172\161"
    AddChild(self.VideoScroll, self:CreateText(UIManager, EmptyHint, 24))
    self:RefreshStatus()
    return
  end
  local Groups = {}
  for i = 1, #Entries do
    local PlayType = Entries[i].PlayType or "?"
    if nil == Groups[PlayType] then
      Groups[PlayType] = {}
    end
    Groups[PlayType][#Groups[PlayType] + 1] = Entries[i]
  end
  local GroupOrder = {
    {
      Key = "A",
      Title = "A  \230\146\173\231\137\135",
      Empty = "\230\151\160 A \231\177\187"
    },
    {
      Key = "B",
      Title = "B  \228\184\128\233\149\156\229\135\186",
      Empty = "\230\151\160 B \231\177\187"
    },
    {
      Key = "C",
      Title = "C  \232\138\130\231\130\185",
      Empty = "\230\151\160 C \231\177\187"
    },
    {
      Key = "D",
      Title = "D",
      Empty = "\230\151\160 D \231\177\187"
    },
    {
      Key = "E1",
      Title = "E1",
      Empty = "\230\151\160 E1 \231\177\187"
    },
    {
      Key = "F",
      Title = "F",
      Empty = "\230\151\160 F \231\177\187"
    }
  }
  local Shown = {}
  for _, Group in ipairs(GroupOrder) do
    Shown[Group.Key] = true
    local List = Groups[Group.Key] or {}
    if #List > 0 or Group.Key == "A" or Group.Key == "B" or Group.Key == "C" then
      self:AddGroupHeader(UIManager, Group.Title)
      if 0 == #List then
        AddChild(self.VideoScroll, self:CreateText(UIManager, Group.Empty, 22), MakeMargin(0, 0, 0, 12))
      else
        self:AddEntryGrid(UIManager, List)
      end
    end
  end
  local ExtraKeys = {}
  for Key, List in pairs(Groups) do
    if not Shown[Key] and #List > 0 then
      ExtraKeys[#ExtraKeys + 1] = Key
    end
  end
  table.sort(ExtraKeys)
  for _, Key in ipairs(ExtraKeys) do
    self:AddGroupHeader(UIManager, Key)
    self:AddEntryGrid(UIManager, Groups[Key])
  end
  self:RefreshStatus()
end

function M:AddGroupHeader(UIManager, Title)
  AddChild(self.VideoScroll, self:CreateText(UIManager, Title, 28), MakeMargin(0, 8, 0, 8))
end

function M:AddEntryGrid(UIManager, Entries)
  local Columns = INFO_COLUMNS
  for Start = 1, #Entries, Columns do
    local Row = UIManager:CreateUWidgetByType("horizontalbox")
    AddChild(self.VideoScroll, Row, MakeMargin(0, 0, 0, 12))
    for Column = 0, Columns - 1 do
      local Index = Start + Column
      local Cell
      if Index <= #Entries then
        Cell = self:CreateInfoCell(UIManager, Entries[Index])
      else
        Cell = UIManager:CreateUWidgetByType("sizebox")
      end
      local CellSlot = AddChild(Row, Cell, MakeMargin(0, 0, 12, 0))
      SetFill(CellSlot)
    end
  end
end

function M:CreateInfoCell(UIManager, Entry)
  local SizeBox = UIManager:CreateUWidgetByType("sizebox")
  local Title = self:FormatEntryTitle(Entry, self:IsSelected(Entry))
  local Lines = math.ceil(CountChars(Title) / 18)
  if Lines < 1 then
    Lines = 1
  elseif Lines > 2 then
    Lines = 2
  end
  if SizeBox and SizeBox.SetHeightOverride then
    SizeBox:SetHeightOverride(math.max(INFO_CELL_HEIGHT, 48 + Lines * 32))
  end
  local bSelected = self:IsSelected(Entry)
  local Button, TitleText = self:CreateButton(UIManager, Title, function()
    self:SelectEntry(Entry)
  end, self.MovieBindIDs, bSelected and COLOR_ENTRY_SELECTED or COLOR_ENTRY_NORMAL, true)
  AddChild(SizeBox, Button)
  self.SelectWidgets[GetEntryKey(Entry)] = {Button = Button, Text = TitleText}
  return SizeBox
end

return M
