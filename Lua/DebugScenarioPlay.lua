local DebugScenarioPlay = {}
DebugScenarioPlay.TabName = "\230\146\173\230\148\190\230\188\148\229\135\186"
DebugScenarioPlay.CustomLayout = "ScenarioPlay"
local Shared = require("Module/CommonSubModule/SubModule_GM/DebugModule/ScenarioPlay/DebugScenarioPlayShared")
local GetDebugPanelClass = Shared.GetDebugPanelClass
local GetUIManager = Shared.GetUIManager
local MakeMargin = Shared.MakeMargin
local MakeSlateColor = Shared.MakeSlateColor
local SetButtonColor = Shared.SetButtonColor
local AddChild = Shared.AddChild
local SetFill = Shared.SetFill
local EnableTextWrap = Shared.EnableTextWrap
local TrimSearchText = Shared.TrimSearchText
local FormatActLabel = Shared.FormatActLabel
local FormatSecLabel = Shared.FormatSecLabel
local HasValidPos = Shared.HasValidPos
local FormatEntryLog = Shared.FormatEntryLog
local PREPARE_STATE_IDLE = Shared.PREPARE_STATE_IDLE
local PREPARE_STATE_PREPARING = Shared.PREPARE_STATE_PREPARING
local PREPARE_STATE_READY = Shared.PREPARE_STATE_READY
local COLOR_TAB_NORMAL = Shared.COLOR_TAB_NORMAL
local COLOR_POI_RISK = Shared.COLOR_POI_RISK
local BUTTON_FONT_SIZE = Shared.BUTTON_FONT_SIZE
local FILTER_MENU_MAX_HEIGHT = Shared.FILTER_MENU_MAX_HEIGHT

function DebugScenarioPlay:InitWidgetsData()
  local DebugPanel = GetDebugPanelClass()
  local MainTab = DebugPanel:GetOrAddMainTabTable(self.TabName)
  MainTab.customLayout = self.CustomLayout
  MainTab.content = MainTab.content or {}
  self:BuildCatalog()
end

function DebugScenarioPlay:CreateText(UIManager, TextValue, FontSize, bWrap, Color)
  local TextWidget = UIManager:CreateUWidgetByType("text")
  if nil == TextWidget then
    return nil
  end
  TextWidget:SetText(TextValue or "")
  if TextWidget.Font then
    TextWidget.Font.Size = FontSize or 32
  end
  self:SetTextColor(TextWidget, Color or {
    1,
    1,
    1,
    1
  })
  EnableTextWrap(TextWidget, true == bWrap)
  return TextWidget
end

function DebugScenarioPlay:SetTextColor(TextWidget, Color)
  if nil == TextWidget or nil == TextWidget.SetColorAndOpacity then
    return
  end
  TextWidget:SetColorAndOpacity(MakeSlateColor(Color or {
    1,
    1,
    1,
    1
  }))
end

function DebugScenarioPlay:CreateButton(UIManager, Label, Callback, BindList, Color, bWrap)
  local Button = UIManager:CreateUWidgetByType("button")
  if nil == Button then
    return nil
  end
  local TextWidget = self:CreateText(UIManager, Label, BUTTON_FONT_SIZE, true == bWrap)
  if TextWidget then
    AddChild(Button, TextWidget)
  end
  SetButtonColor(Button, Color or COLOR_TAB_NORMAL)
  if Callback then
    local List = BindList or self.BindIDs
    List[#List + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Button.OnClicked, self, Callback)
  end
  return Button, TextWidget
end

function DebugScenarioPlay:UnbindDelegates(BindList)
  local List = BindList or {}
  for i = 1, #List do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(List[i])
  end
end

function DebugScenarioPlay:Mount(DebugPanel)
  self:Unmount()
  self.DebugPanel = DebugPanel
  self.BindIDs = {}
  self.MovieBindIDs = {}
  self.FilterBindIDs = {}
  self.SearchBindIDs = {}
  self.FilterMenuBindIDs = {}
  self.SelectLabels = {}
  self.SelectWidgets = {}
  self.OpenFilterKey = nil
  self.PrepareButton = nil
  self.PrepareButtonText = nil
  self.LoadButton = nil
  self.LoadButtonText = nil
  if nil == self.Entries or 0 == self.CatalogCount then
    self:BuildCatalog()
  end
  self:StartCatalogHydrate()
  self:ValidateSelection()
  local UIManager = GetUIManager()
  if nil == UIManager or nil == DebugPanel or nil == DebugPanel.WidgetBP then
    _SP.Logger.LogWarn("DebugScenarioPlay:Mount UIManager or DebugPanel is nil")
    return self.BindIDs
  end
  local Root = UIManager:CreateUWidgetByType("verticalbox")
  if nil == Root then
    _SP.Logger.LogWarn("DebugScenarioPlay:Mount create root failed")
    return self.BindIDs
  end
  self.RootWidget = Root
  AddChild(Root, self:CreateText(UIManager, "\230\146\173\230\148\190\230\188\148\229\135\186", 36), MakeMargin(0, 0, 0, 12))
  local FilterRow = UIManager:CreateUWidgetByType("horizontalbox")
  AddChild(Root, FilterRow, MakeMargin(0, 0, 0, 8))
  self.FilterRow = FilterRow
  self:RebuildFilterRow(UIManager, FilterRow)
  self:CreateSearchRow(UIManager, Root)
  local FilterMenuBox = UIManager:CreateUWidgetByType("sizebox")
  if FilterMenuBox and FilterMenuBox.SetHeightOverride then
    FilterMenuBox:SetHeightOverride(FILTER_MENU_MAX_HEIGHT)
  end
  AddChild(Root, FilterMenuBox, MakeMargin(0, 0, 0, 8))
  self.FilterMenuBox = FilterMenuBox
  local FilterMenuScroll = UIManager:CreateUWidgetByType("scrollbox")
  if FilterMenuScroll then
    FilterMenuScroll:SetOrientation(UE.EOrientation.Orient_Vertical)
    AddChild(FilterMenuBox, FilterMenuScroll)
  end
  self.FilterMenuScroll = FilterMenuScroll
  self:CloseFilterMenu()
  self.StatusText = self:CreateText(UIManager, self:GetStatusText(), 24, true)
  AddChild(Root, self.StatusText, MakeMargin(0, 0, 0, 4))
  self.StatusPOIText = self:CreateText(UIManager, "", 24, true, COLOR_POI_RISK)
  AddChild(Root, self.StatusPOIText, MakeMargin(0, 0, 0, 12))
  self:RefreshStatus()
  local VideoScroll = UIManager:CreateUWidgetByType("scrollbox")
  if VideoScroll then
    VideoScroll:SetOrientation(UE.EOrientation.Orient_Vertical)
    local ScrollSlot = AddChild(Root, VideoScroll)
    SetFill(ScrollSlot)
  end
  self.VideoScroll = VideoScroll
  self:RebuildList(UIManager)
  if self.PendingTeleport then
    self:BindJumpWait()
    if self:HasReachedJumpStep() then
      self:LogConsole(string.format("[DebugScenarioPlay] \233\135\141\229\188\128\233\157\162\230\157\191\230\151\182\229\183\178\229\136\176\232\190\190 step=%s %s", tostring(self.PendingTeleport.JumpStep), self:FormatWorldDebug()))
      self:FinishTeleportAndPrepare()
    end
  end
  DebugPanel.WidgetBP.ContentPanel:AddChild(Root)
  local Slot = Root.Slot
  if Slot then
    Slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
    Slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  end
  return self.BindIDs
end

function DebugScenarioPlay:RefreshStatus()
  if self.StatusText then
    self.StatusText:SetText(self:GetStatusText())
  end
  if self.StatusPOIText == nil then
    return
  end
  local POILine, bRisk = self:FormatPOIVisibilityLine(self.SelectedEntry)
  if nil ~= POILine and "" ~= POILine then
    self.StatusPOIText:SetText(POILine)
    self:SetTextColor(self.StatusPOIText, bRisk and COLOR_POI_RISK or {
      1,
      1,
      1,
      1
    })
    self.StatusPOIText:SetVisibility(UE.ESlateVisibility.Visible)
  else
    self.StatusPOIText:SetText("")
    self.StatusPOIText:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function DebugScenarioPlay:FormatPlayLocateLog(Entry, Info)
  if not Info then
    return string.format("[DebugScenarioPlay] \229\174\154\228\189\141 %s \229\156\176\229\155\190=\230\151\160 \229\157\144\230\160\135=\230\151\160", FormatEntryLog(Entry))
  end
  local MapText = "\230\151\160"
  if Info.JumpMap and Info.JumpMap ~= "" then
    MapText = string.format("%s(%s)", tostring(Info.JumpMap), self:FormatMapSourceName(Info.MapSource))
  end
  local PosText = "\230\151\160"
  if HasValidPos(Info.X, Info.Y, Info.Z) then
    PosText = string.format("%.0f,%.0f,%.0f(%s)%s", tonumber(Info.X) or 0, tonumber(Info.Y) or 0, tonumber(Info.Z) or 0, self:FormatPosSourceName(Info.PosSource), self:FormatPosRange(Info))
  end
  local Extra = ""
  if Info.BSequenceId ~= nil then
    Extra = Extra .. string.format(" BSequenceId=%s", tostring(Info.BSequenceId))
  end
  if nil ~= Info.TaskId then
    Extra = Extra .. string.format(" TaskId=%s", tostring(Info.TaskId))
  end
  return string.format("[DebugScenarioPlay] \229\174\154\228\189\141 %s \229\156\176\229\155\190=%s \229\157\144\230\160\135=%s%s", FormatEntryLog(Entry), MapText, PosText, Extra)
end

function DebugScenarioPlay:GetStatusText()
  if not self:IsCatalogReady() then
    return self:GetCatalogHydrateText()
  end
  if not self:CanShowEntries() then
    return "\232\175\183\233\128\137\230\139\169\231\177\187\229\158\139\227\128\129\229\185\149\229\146\140\232\138\130\239\188\140\230\136\150\230\144\156\231\180\162 ID / \229\144\141\231\167\176"
  end
  local FilterDesc
  if self:HasSearchText() then
    if self.SelectedTypeId ~= nil then
      FilterDesc = string.format("%s / \230\144\156\231\180\162\227\128\140%s\227\128\141", self:GetTypeLabel(self.SelectedTypeId), TrimSearchText(self.SearchText))
    else
      FilterDesc = string.format("\230\144\156\231\180\162\227\128\140%s\227\128\141", TrimSearchText(self.SearchText))
    end
  else
    FilterDesc = string.format("%s / %s / %s", self:GetTypeLabel(self.SelectedTypeId), FormatActLabel(self.SelectedAct), FormatSecLabel(self.SelectedSce or 0))
  end
  local Visible = self:GetVisibleEntries()
  local Entry = self.SelectedEntry
  local PrepareDesc = ""
  if self.PrepareState == PREPARE_STATE_PREPARING then
    if self.PendingTeleport then
      if self.PendingTeleport.JumpStep == "Leave" then
        PrepareDesc = "    \230\173\163\229\156\168\231\166\187\229\188\128\229\137\175\230\156\172"
      elseif self.PendingTeleport.JumpStep == "World" then
        PrepareDesc = "    \230\173\163\229\156\168\232\191\155\229\133\165\229\164\167\228\184\150\231\149\140"
      elseif self.PendingTeleport.JumpStep == "Dungeon" then
        PrepareDesc = "    \230\173\163\229\156\168\232\191\155\229\133\165\229\137\175\230\156\172"
      else
        PrepareDesc = "    \230\173\163\229\156\168\232\183\179\229\133\179"
      end
    elseif self.PendingPrepareCoord then
      PrepareDesc = "    \230\173\163\229\156\168\228\188\160\233\128\129"
    elseif self.PendingPrepareAfterIdle then
      PrepareDesc = "    \230\173\163\229\156\168\231\173\137\228\184\138\228\184\128\229\156\186\230\148\182\229\174\140(\229\143\165\230\159\132/\232\191\135\230\184\161\232\174\176\229\189\149/GSD)"
    else
      PrepareDesc = "    \230\173\163\229\156\168\229\135\134\229\164\135"
    end
  elseif self.PrepareState == PREPARE_STATE_READY then
    PrepareDesc = "    \229\183\178\229\135\134\229\164\135\239\188\140\229\143\175\231\130\185\230\188\148\229\135\186\229\138\160\232\189\189\230\146\173\230\148\190"
  end
  if nil == Entry then
    return string.format("%s    %d \230\157\161    \231\130\185\233\128\137\228\184\128\230\157\161\230\188\148\229\135\186", FilterDesc, #Visible)
  end
  local Info = self:GetPlayInfo(Entry)
  local Extra = ""
  if Info and Info.JumpMap then
    Extra = tostring(Info.JumpMap) .. self:FormatMapSource(Info.MapSource)
  else
    Extra = "\230\151\160\229\175\185\229\186\148\229\156\176\229\155\190"
  end
  if HasValidPos(Info and Info.X, Info and Info.Y, Info and Info.Z) then
    Extra = Extra .. string.format("  %.0f,%.0f,%.0f%s%s", Info.X, Info.Y, Info.Z, self:FormatPosSource(Info.PosSource), self:FormatPosRange(Info))
  else
    Extra = Extra .. "  \230\151\160\229\157\144\230\160\135"
  end
  local Basic = Entry.BasicInfo
  if nil == Basic or "" == Basic then
    Basic = string.format("\229\137\167\230\131\133\229\174\158\228\190\139ID:%s", tostring(Entry.Id))
  end
  return string.format("%s    \229\183\178\233\128\137 [%s] %s    \229\133\177 %d \230\157\161%s\n%s\n\229\156\176\229\155\190:%s", FilterDesc, Entry.PlayType or "?", tostring(Entry.Id), #Visible, PrepareDesc, Basic, Extra)
end

function DebugScenarioPlay:OnPrepareClicked()
  local Entry = self.SelectedEntry
  if nil == Entry or nil == Entry.Id then
    return
  end
  if self.PrepareState == PREPARE_STATE_PREPARING then
    return
  end
  self.PrepareState = PREPARE_STATE_PREPARING
  self.PreparedEntryKey = nil
  self:RefreshFilterButtons()
  self:RefreshStatus()
  if self.OnPrepareRequested then
    self.OnPrepareRequested(self, Entry, function()
      self:NotifyPrepareComplete(Entry)
    end)
    return
  end
  self:StartPrepareFlow(Entry)
end

function DebugScenarioPlay:OnLoadClicked()
  if self.PrepareState ~= PREPARE_STATE_READY then
    self:ShowToast("\232\175\183\229\133\136\231\130\185\230\188\148\229\135\186\229\135\134\229\164\135")
    return
  end
  local Entry = self.SelectedEntry
  if nil == Entry then
    return
  end
  self:PlaySelectedScenario(Entry)
end

function DebugScenarioPlay:NotifyLoadPOIToast(Entry)
  local Text = self.FormatPOIRiskToast and self:FormatPOIRiskToast(Entry)
  if nil == Text or "" == Text then
    return
  end
  self:ShowToast(Text)
end

function DebugScenarioPlay:ShowToast(Message)
  local Popup
  if self.DebugPanel then
    Popup = self.DebugPanel:GetOtherSubModule("Popup")
  end
  if nil == Popup then
    local Current = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
    Popup = Current and Current.GetSubModule and Current:GetSubModule("Popup")
  end
  if Popup then
    Popup:GetSubModuleSystem("PopupSystem"):ShowToastWidget(Message)
  end
end

function DebugScenarioPlay:Unmount()
  self:StopScenarioPlayStateWatch()
  self.bPlayRequested = nil
  self:CloseFilterMenu()
  if nil == self.PendingTeleport and nil == self.PendingPrepareCoord then
    self:ClearTeleportWait()
  end
  self:UnbindPrepareDelegate()
  self:UnbindDelegates(self.MovieBindIDs)
  self.MovieBindIDs = {}
  self:UnbindDelegates(self.FilterBindIDs)
  self.FilterBindIDs = {}
  self:UnbindDelegates(self.SearchBindIDs)
  self.SearchBindIDs = {}
  self:UnbindDelegates(self.BindIDs)
  self.BindIDs = {}
  self.FilterMenuBindIDs = {}
  self.SelectLabels = {}
  self.SelectWidgets = {}
  self.RootWidget = nil
  self.FilterRow = nil
  self.SearchRow = nil
  self.SearchInput = nil
  self.SearchEdit = nil
  self.FilterMenuBox = nil
  self.FilterMenuScroll = nil
  self.VideoScroll = nil
  self.ChapterButtonText = nil
  self.ActButtonText = nil
  self.SceButtonText = nil
  self.TaskTypeButtonText = nil
  self.StatusText = nil
  self.StatusPOIText = nil
  self.PrepareButton = nil
  self.PrepareButtonText = nil
  self.LoadButton = nil
  self.LoadButtonText = nil
  self.OpenFilterKey = nil
  self.DebugPanel = nil
end

local function MixIn(ModulePath)
  package.loaded[ModulePath] = nil
  local Methods = require(ModulePath)
  for Name, Method in pairs(Methods) do
    DebugScenarioPlay[Name] = Method
  end
end

MixIn("Module/CommonSubModule/SubModule_GM/DebugModule/ScenarioPlay/DebugScenarioPlayFilter")
MixIn("Module/CommonSubModule/SubModule_GM/DebugModule/ScenarioPlay/DebugScenarioPlayList")
MixIn("Module/CommonSubModule/SubModule_GM/DebugModule/ScenarioPlay/DebugScenarioPlayPOI")
MixIn("Module/CommonSubModule/SubModule_GM/DebugModule/ScenarioPlay/DebugScenarioPlayTravel")
MixIn("Module/CommonSubModule/SubModule_GM/DebugModule/ScenarioPlay/DebugScenarioPlayLaunch")
MixIn("Module/CommonSubModule/SubModule_GM/DebugModule/ScenarioPlay/DebugScenarioPlayEnvironment")
return DebugScenarioPlay
