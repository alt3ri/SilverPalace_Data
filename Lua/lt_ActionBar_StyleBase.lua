local UIActionBarStyleBase = {}
local INITIAL_ENTRY_CAPACITY = 8

function UIActionBarStyleBase:OnInit_Base(ManagerSystem, ControllerId, Style, InBShow)
  self.ManagerSystem = ManagerSystem
  self.SelectedStyle = Style
  self:SetShow_Base(InBShow)
  self:SetControllerId_Base(ControllerId)
  self:OnInit()
end

function UIActionBarStyleBase:OnUnInit_Base()
  self.EntryInfos = nil
  if self.EntryList then
    self.EntryList:ClearItems()
  end
  self:OnUnInit()
  self.ManagerSystem = nil
  self.CurrentControllerId = nil
  self.SelectedStyle = nil
  self.EntryInfos = nil
  self.EntryList = nil
  self.bShow = nil
end

function UIActionBarStyleBase:SetControllerId_Base(ControllerId)
  self.CurrentControllerId = ControllerId
end

function UIActionBarStyleBase:SetEntries_Base(InEntryInfos)
  self.EntryInfos = {}
  if not InEntryInfos then
    return
  end
  if InEntryInfos.Num and InEntryInfos.Get then
    local count = InEntryInfos:Num()
    for i = 1, count do
      local info = InEntryInfos:Get(i)
      self.EntryInfos[i] = {
        LocalizationId = info.LocalizationId or 0,
        bHlod = info.bHlod or false,
        KeyLocalizationId = info.KeyLocalizationId or 0
      }
    end
    return
  end
  for index, info in ipairs(InEntryInfos) do
    self.EntryInfos[index] = {
      LocalizationId = info.LocalizationId or 0,
      bHlod = info.bHlod or false,
      KeyLocalizationId = info.KeyLocalizationId or 0
    }
  end
end

function UIActionBarStyleBase:SetShow_Base(bShow)
  self.bShow = bShow
end

function UIActionBarStyleBase:HasEntries_Base()
  return self.EntryInfos ~= nil and #self.EntryInfos > 0
end

function UIActionBarStyleBase:ShouldShow_Base()
  return self.bShow and self:HasEntries_Base()
end

function UIActionBarStyleBase:OnInit()
end

function UIActionBarStyleBase:OnUnInit()
end

function UIActionBarStyleBase:InitializeEntryList_Base(EntryList)
  self.EntryList = EntryList
  EntryList:SetEntryGenerationBudget(0)
  local Capacity = EntryList:GetEntryListNum()
  if Capacity < INITIAL_ENTRY_CAPACITY then
    EntryList:AddItems(INITIAL_ENTRY_CAPACITY - Capacity)
    EntryList:RequestRefresh()
  end
  self:UpdateEntries()
end

function UIActionBarStyleBase:UpdateEntries()
  if not self.EntryList then
    return
  end
  local Capacity = self.EntryList:GetEntryListNum()
  local RequiredCapacity = math.max(INITIAL_ENTRY_CAPACITY, self.EntryInfos and #self.EntryInfos or 0)
  local bCapacityChanged = false
  if Capacity < RequiredCapacity then
    self.EntryList:AddItems(RequiredCapacity - Capacity)
    Capacity = RequiredCapacity
    bCapacityChanged = true
  end
  for ItemIndex = 0, Capacity - 1 do
    local ItemWidget = self.EntryList:GetEntryWidgetFromItem(ItemIndex)
    if ItemWidget then
      self:OnUMGInputPromptTextInitialized(nil, ItemIndex, ItemWidget)
    end
  end
  if bCapacityChanged then
    self.EntryList:RequestRefresh()
  end
  self:UpdateVisibility()
end

function UIActionBarStyleBase:UpdateVisibility()
end

function UIActionBarStyleBase:Refresh()
  self:UpdateEntries()
end

function UIActionBarStyleBase:SetSlotWidget(SlotWidget)
end

function UIActionBarStyleBase:OnUMGInputPromptTextInitialized(_DelegateId, ItemIndex, ItemWidget)
  if not ItemWidget then
    return
  end
  local EntryInfo = self.EntryInfos and self.EntryInfos[ItemIndex + 1]
  local Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  if ItemIndex <= 1 and self.EntryInfos and 1 == #self.EntryInfos then
    EntryInfo = self.EntryInfos[1]
    Visibility = 0 == ItemIndex and UE.ESlateVisibility.Hidden or UE.ESlateVisibility.SelfHitTestInvisible
  end
  if not EntryInfo then
    if ItemWidget:GetVisibility() ~= UE.ESlateVisibility.Collapsed then
      ItemWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    return
  end
  if ItemWidget:GetVisibility() ~= Visibility then
    ItemWidget:SetVisibility(Visibility)
  end
  if ItemWidget.Text_InputPrompt then
    ItemWidget.Text_InputPrompt:SetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(EntryInfo.LocalizationId)))
  end
  if ItemWidget.UMG_InputPrompt then
    if EntryInfo.KeyLocalizationId <= 0 then
      ItemWidget.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      ItemWidget.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      ItemWidget.UMG_InputPrompt:WBPSetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(EntryInfo.KeyLocalizationId)))
    end
  end
end

return UIActionBarStyleBase
