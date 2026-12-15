local s_CSM_HDUI_HomesteadDecorationUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TestMaxFurnitureCount = 4

local function IsPositiveID(Value)
  return type(Value) == "number" and Value > 0 and Value < math.huge and 0 == Value % 1
end

local function CompareRoomAreaOrder(A, B)
  if A.AreaID ~= B.AreaID then
    return A.AreaID < B.AreaID
  end
  return A.Room.AreaId < B.Room.AreaId
end

function s_CSM_HDUI_HomesteadDecorationUI:PrepareOpen(Params)
  self:ResetOpenContext()
  local LoadParams = type(Params) == "table" and Params.LoadParams or nil
  if nil ~= LoadParams and type(LoadParams) ~= "table" then
    self.OpenError = "Invalid decoration load parameters"
    return false
  end
  local OpenParams = {}
  if LoadParams and nil ~= LoadParams.HomesteadDecorationUI then
    OpenParams = LoadParams.HomesteadDecorationUI
  end
  if type(OpenParams) ~= "table" then
    self.OpenError = "Invalid decoration open parameters"
    return false
  end
  self.Homestead = self:GetOtherSubModule("Homestead")
  local HouseID = self.Homestead and self.Homestead:GetCurrentInteriorHouseID()
  local ReturnContext = Params and Params.SwitcherParams and Params.SwitcherParams.OpenContext
  if ReturnContext and ReturnContext.HouseID == HouseID then
    OpenParams = ReturnContext
  end
  local EntryMode = OpenParams.EntryMode
  if nil == EntryMode then
    EntryMode = "Decoration"
  end
  if "Decoration" ~= EntryMode and "FixedFurniture" ~= EntryMode then
    self.OpenError = "Unknown decoration entry mode"
    return false
  end
  if not IsPositiveID(HouseID) or nil ~= OpenParams.HouseID and OpenParams.HouseID ~= HouseID then
    self.OpenError = "Decoration requires the current interior house"
    return false
  end
  if nil ~= OpenParams.AreaID and not IsPositiveID(OpenParams.AreaID) then
    self.OpenError = "Invalid decoration area ID"
    return false
  end
  if "FixedFurniture" == EntryMode and not IsPositiveID(OpenParams.PositionID) then
    self.OpenError = "Fixed furniture requires a position ID"
    return false
  end
  if nil ~= OpenParams.TargetPath and ("table" ~= type(OpenParams.TargetPath) or nil ~= next(OpenParams.TargetPath)) then
    self.OpenError = "Attached furniture editing is not supported"
    return false
  end
  self.OpenContext = {
    EntryMode = EntryMode,
    HouseID = HouseID,
    AreaID = OpenParams.AreaID,
    PositionID = "FixedFurniture" == EntryMode and OpenParams.PositionID or nil,
    TargetPath = {}
  }
  self.HomeDecoration = self:GetOtherSubModule("HomeDecoration")
  self.bTestMaxFurnitureCount = OpenParams.TestMaxFurnitureCount == true
  self.bTestSkipFurniturePreview = true == OpenParams.TestSkipFurniturePreview
  return true
end

function s_CSM_HDUI_HomesteadDecorationUI:GetOpenContext()
  if self.OpenContext then
    return _SP.DeepCopyTable(self.OpenContext, {})
  end
end

function s_CSM_HDUI_HomesteadDecorationUI:ResetOpenContext()
  self:EndEditing()
  self.bInitialEntry = false
  if self.InventoryBindID then
    self.Homestead:UnRegisterFurnitureInventoryChangedDelegate(self.InventoryBindID)
    self.InventoryBindID = nil
  end
  self.OpenContext = nil
  self.OpenError = nil
  self.LoadState = "Idle"
  self._bWaitingFurnitureSnapshot = false
  self.DataError = nil
  self.Rooms = {}
  self.Slots = {}
  self.Candidates = {}
  self.SlotsByArea = {}
  self.SlotDataByPosition = {}
  self.TestAppliedFurniture = {}
  self.DisplayCache = {}
  self.SlotAreaNameByID = {}
  self.SlotOrderByID = {}
  self.AreaID = nil
  self.PositionID = nil
  self.CandidateSlotID = nil
  self.SelectedFurnitureID = nil
  self.HighlightSlotID = nil
  self.bTestMaxFurnitureCount = false
  self.bTestSkipFurniturePreview = false
  self.Homestead = nil
  self.HomeDecoration = nil
end

function s_CSM_HDUI_HomesteadDecorationUI:OnConstruct(waitingList)
  self.StateChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:ResetOpenContext()
end

function s_CSM_HDUI_HomesteadDecorationUI:OnInitialize()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HomesteadDecorationUI,
    WidgetName = "UMG_RealtySystem_Customize"
  })
end

function s_CSM_HDUI_HomesteadDecorationUI:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
  self:PrepareOpen(Params)
end

function s_CSM_HDUI_HomesteadDecorationUI:OnSystemFunctionActive(Params, SystemFunctionType)
  local Selection = Params and Params.SwitcherParams
  local ReturnContext = Selection and Selection.OpenContext
  local bRestoreSelection = self.OpenContext and ReturnContext and ReturnContext.HouseID == self.OpenContext.HouseID and ReturnContext.EntryMode == self.OpenContext.EntryMode and ReturnContext.PositionID == self.OpenContext.PositionID
  self.bInitialEntry = not bRestoreSelection
  if bRestoreSelection then
    self.AreaID = Selection.AreaID
    self.PositionID = Selection.PositionID
    self.CandidateSlotID = Selection.CandidateSlotID
    if self.OpenContext.EntryMode == "Decoration" then
      self.OpenContext.AreaID = nil
    end
  end
  self:BeginLoad()
  if bRestoreSelection then
    self._PendingFurnitureSelection = {
      AreaID = Selection.AreaID,
      PositionID = Selection.PositionID,
      CandidateSlotID = Selection.CandidateSlotID,
      SelectedFurnitureID = Selection.SelectedFurnitureID
    }
  end
  self.ViewModel:OpenWidget("UMG_RealtySystem_Customize")
end

function s_CSM_HDUI_HomesteadDecorationUI:IsInitialEntry()
  return self.bInitialEntry == true
end

function s_CSM_HDUI_HomesteadDecorationUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self.HandleProxy and self.HandleProxy:IsSwitcherParamsValuable() and self.OpenContext then
    local OpenContext = self:GetOpenContext()
    OpenContext.TestMaxFurnitureCount = self.bTestMaxFurnitureCount
    OpenContext.TestSkipFurniturePreview = self.bTestSkipFurniturePreview
    local Pending = self._PendingFurnitureSelection
    local SelectedFurnitureID = self.SelectedFurnitureID
    if Pending and Pending.AreaID == self.AreaID and Pending.PositionID == self.PositionID and Pending.CandidateSlotID == self.CandidateSlotID then
      SelectedFurnitureID = Pending.SelectedFurnitureID
    end
    self.HandleProxy:SetSwitcherParams(SystemFunctionType, {
      OpenContext = OpenContext,
      AreaID = self.AreaID,
      PositionID = self.PositionID,
      CandidateSlotID = self.CandidateSlotID,
      SelectedFurnitureID = SelectedFurnitureID
    })
  end
  if self.HandleProxy then
    self.HandleProxy:CloseWidget(self.ParentSubModule, self.HandleProxy.FunctionHandleParam)
  end
end

function s_CSM_HDUI_HomesteadDecorationUI:OnSystemFunctionUnLoad(Params, SystemFunctionType)
  self:ResetOpenContext()
end

function s_CSM_HDUI_HomesteadDecorationUI:TryExitSystem()
  if self.HandleProxy then
    return self.HandleProxy:TryExitSystem()
  end
  return false
end

function s_CSM_HDUI_HomesteadDecorationUI:RegisterStateChangedDelegate(LuaObject, Callback)
  return self.StateChangedDelegate:Register(LuaObject, Callback)
end

function s_CSM_HDUI_HomesteadDecorationUI:UnRegisterStateChangedDelegate(BindID)
  self.StateChangedDelegate:UnRegister(BindID)
end

function s_CSM_HDUI_HomesteadDecorationUI:NotifyStateChanged()
  if self.StateChangedDelegate then
    self.StateChangedDelegate:Broadcast()
  end
end

function s_CSM_HDUI_HomesteadDecorationUI:_ClearSlotHighlight()
  if self.HighlightSlotID ~= nil and nil ~= self.HomeDecoration then
    local bAccepted = self.HomeDecoration:SetSlotActorOutline(self.HighlightSlotID, false) == true
    _SP.Logger.Log(string.format("[HomesteadDecorationUI] SetSlotActorOutline SlotID=%s bEnable=false Result=%s", tostring(self.HighlightSlotID), tostring(bAccepted)))
  end
  self.HighlightSlotID = nil
end

function s_CSM_HDUI_HomesteadDecorationUI:_ApplySlotHighlight(PositionID)
  self:_ClearSlotHighlight()
  PositionID = tonumber(PositionID)
  if nil == PositionID or PositionID <= 0 or nil == self.HomeDecoration then
    return false
  end
  local bAccepted = self.HomeDecoration:SetSlotActorOutline(PositionID, true) == true
  _SP.Logger.Log(string.format("[HomesteadDecorationUI] SetSlotActorOutline SlotID=%s bEnable=true Result=%s", tostring(PositionID), tostring(bAccepted)))
  if bAccepted then
    self.HighlightSlotID = PositionID
    return true
  end
  return false
end

function s_CSM_HDUI_HomesteadDecorationUI:BeginLoad()
  if not self.OpenContext then
    return false
  end
  self:EndEditing()
  self.LoadState = "Loading"
  self.DataError = nil
  self.SlotAreaNameByID = {}
  self.SlotOrderByID = {}
  local SubAreaTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HomeSubAreaTable) or {}
  for _, SubArea in pairs(SubAreaTable) do
    if SubArea.ID then
      self.SlotAreaNameByID[SubArea.ID] = SubArea.AreaName
      self.SlotOrderByID[SubArea.ID] = SubArea.Order
    end
  end
  self.Rooms, self.Slots, self.Candidates = {}, {}, {}
  self.SlotsByArea, self.SlotDataByPosition = {}, {}
  if not self:IsCurrentHouse() then
    self:FinishLoad("Furniture data does not belong to the current house")
    return false
  end
  if not self.InventoryBindID then
    self.InventoryBindID = self.Homestead:RegisterFurnitureInventoryChangedDelegate(self, self.OnInventoryChanged)
  end
  if self.OpenContext.EntryMode == "Decoration" then
    local Rooms = self.Homestead:GetHouseFurnitureRooms(self.OpenContext.HouseID)
    if nil == Rooms then
      self:FinishLoad("Furniture room configuration unavailable")
      return false
    end
    local AreaTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HomeAreaTable) or {}
    local AreaOrderByID = {}
    for _, Area in pairs(AreaTable) do
      local ID = tonumber(Area.ID)
      if nil ~= ID then
        AreaOrderByID[ID] = tonumber(Area.AreaID)
      end
    end
    local RoomEntries = {}
    for _, Room in ipairs(Rooms) do
      RoomEntries[#RoomEntries + 1] = {
        Room = Room,
        AreaID = AreaOrderByID[Room.AreaId] or math.huge
      }
    end
    table.sort(RoomEntries, CompareRoomAreaOrder)
    for _, Entry in ipairs(RoomEntries) do
      self.Rooms[#self.Rooms + 1] = Entry.Room
    end
  end
  local bLoaded, Error = self:LoadTabData()
  if not bLoaded then
    self:FinishLoad(Error)
    return false
  end
  self:FinishLoad(nil)
  return true
end

function s_CSM_HDUI_HomesteadDecorationUI:FinishLoad(Error)
  if self.LoadState == "Loading" then
    self.LoadState = Error and "Failed" or "Ready"
    self.DataError = Error
    self:NotifyStateChanged()
  end
end

function s_CSM_HDUI_HomesteadDecorationUI:OnInventoryChanged()
  if not self:IsCurrentHouse() then
    return
  end
  if self.LoadState ~= "Ready" and not self._bWaitingFurnitureSnapshot then
    return
  end
  local Snapshot = self.Homestead:GetHouseFurnitureSnapshot(self.OpenContext.HouseID)
  if nil == Snapshot then
    if self._bWaitingFurnitureSnapshot then
      return
    end
    self._bWaitingFurnitureSnapshot = true
    self.LoadState = "Loading"
    self:EndEditing()
    self.SelectedFurnitureID = nil
    self.TestAppliedFurniture = {}
    self.DataError = nil
    self.SlotsByArea, self.SlotDataByPosition = {}, {}
    self.Slots, self.Candidates = {}, {}
    self:NotifyStateChanged()
    return
  end
  if self._bWaitingFurnitureSnapshot then
    self._bWaitingFurnitureSnapshot = false
    if self.OpenContext.EntryMode == "Decoration" then
      self.OpenContext.AreaID = nil
    end
    self:BeginLoad()
    return
  end
  if self.LoadState == "Ready" then
    local PreviousCandidateSlotID = self.CandidateSlotID
    local bLoaded, Error = self:LoadTabData()
    if not bLoaded or self.PositionID and not self:RefreshCandidates(false) then
      self:EndEditing()
      self.LoadState = "Failed"
      self.DataError = Error or "Furniture inventory unavailable"
      self.SlotsByArea, self.SlotDataByPosition = {}, {}
      self.Slots, self.Candidates = {}, {}
    elseif PreviousCandidateSlotID ~= self.CandidateSlotID and self.PositionID then
      self.SelectedFurnitureID = self.OpenContext.EntryMode == "FixedFurniture" and self:GetAppliedAttachmentFurnitureID(self.PositionID) or self:GetAppliedFurnitureID(self.PositionID)
      if self.bOwnPreview and "Ready" == self.CameraState and not self.Homestead:PreviewFurniture(self.PositionID, self:GetAppliedFurnitureID(self.PositionID)) then
        self:EndEditing()
        self.CameraState = "Failed"
        self.DataError = "Furniture model restore failed"
      end
    end
    self:NotifyStateChanged()
  end
end

function s_CSM_HDUI_HomesteadDecorationUI:GetPageState()
  local SelectedSlotID = self.PositionID
  if self.OpenContext and self.OpenContext.EntryMode == "FixedFurniture" then
    SelectedSlotID = self.CandidateSlotID
  end
  return _SP.DeepCopyTable({
    LoadState = self.LoadState,
    Error = self.DataError,
    Rooms = self.Rooms,
    Slots = self.Slots,
    Candidates = self.Candidates,
    AreaID = self.AreaID,
    PositionID = self.PositionID,
    SelectedSlotID = SelectedSlotID,
    SelectedFurnitureID = self.SelectedFurnitureID,
    CameraState = self.CameraState,
    bTestSkipFurniturePreview = self.bTestSkipFurniturePreview
  }, {})
end

function s_CSM_HDUI_HomesteadDecorationUI:GetSlotAreaNameID(SlotID)
  return self.SlotAreaNameByID[SlotID]
end

function s_CSM_HDUI_HomesteadDecorationUI:GetTabFurnitureIDs(Kind, BusinessID)
  local FurnitureIDs, Seen = {}, {}
  if self.LoadState ~= "Ready" then
    return FurnitureIDs
  end
  
  local function AddCandidates(Candidates)
    for _, Candidate in ipairs(Candidates or {}) do
      local FurnitureID = Candidate.FurnitureId
      if not Seen[FurnitureID] then
        Seen[FurnitureID] = true
        FurnitureIDs[#FurnitureIDs + 1] = FurnitureID
      end
    end
  end
  
  if "Room" == Kind then
    for _, Slot in ipairs(self.SlotsByArea[BusinessID] or {}) do
      local SlotData = self.SlotDataByPosition[Slot.SlotId]
      if SlotData then
        AddCandidates(SlotData.Candidates)
      end
    end
  elseif self.OpenContext.EntryMode == "FixedFurniture" then
    local SlotData = self.SlotDataByPosition[self.OpenContext.PositionID]
    if SlotData then
      AddCandidates(SlotData.CandidatesBySlot[BusinessID])
    end
  else
    local SlotData = self.SlotDataByPosition[BusinessID]
    if SlotData then
      AddCandidates(SlotData.Candidates)
    end
  end
  table.sort(FurnitureIDs)
  return FurnitureIDs
end

function s_CSM_HDUI_HomesteadDecorationUI:GetAppliedFurnitureID(PositionID)
  if self.bTestSkipFurniturePreview and self.TestAppliedFurniture[PositionID] then
    return self.TestAppliedFurniture[PositionID]
  end
  local SlotData = self.SlotDataByPosition[PositionID]
  local Placement = SlotData and SlotData.Placement
  return Placement and Placement.furniture_id
end

function s_CSM_HDUI_HomesteadDecorationUI:GetAppliedAttachmentFurnitureID(PositionID, CandidateSlotID)
  local SlotData = self.SlotDataByPosition[PositionID]
  local Candidates = SlotData and SlotData.CandidatesBySlot[CandidateSlotID or self.CandidateSlotID]
  for _, Candidate in ipairs(Candidates or {}) do
    if Candidate.IsEquipped then
      return Candidate.FurnitureId
    end
  end
  return 0
end

function s_CSM_HDUI_HomesteadDecorationUI:IsCurrentHouse()
  return self.OpenContext ~= nil and nil ~= self.Homestead and self.Homestead:GetCurrentInteriorHouseID() == self.OpenContext.HouseID
end

function s_CSM_HDUI_HomesteadDecorationUI:GetFurnitureDisplayData(FurnitureID, ItemID)
  local CachedData = self.DisplayCache[FurnitureID]
  if nil ~= CachedData and CachedData.ItemID == ItemID then
    return CachedData
  end
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  local ItemData = IsPositiveID(ItemID) and ItemTableReader and ItemTableReader:GetItemInfoById(ItemID)
  local ItemRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HomeDecorationItemTable, FurnitureID)
  local DisplayData = {
    SizeType = ItemRow and ItemRow.SizeType
  }
  if not ItemData then
    self.DisplayCache[FurnitureID] = DisplayData
    return DisplayData
  end
  local Name = ItemData.Name
  if type(Name) == "number" then
    Name = _SP.MultiLanguageManager:GetLanguageTransData(Name)
  end
  DisplayData.ItemID = ItemID
  DisplayData.Name = "" ~= Name and Name or nil
  DisplayData.Rare = ItemData.Rare
  DisplayData.IconPath = ItemData.Icon
  DisplayData.BgPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, ItemData.Rare)
  self.DisplayCache[FurnitureID] = DisplayData
  return DisplayData
end

function s_CSM_HDUI_HomesteadDecorationUI:PrepareCandidateDisplayData(Candidates)
  for _, Candidate in ipairs(Candidates) do
    local DisplayData = self:GetFurnitureDisplayData(Candidate.FurnitureId, Candidate.ItemId)
    if DisplayData then
      Candidate.ItemID = DisplayData.ItemID
      Candidate.Name = DisplayData.Name
      Candidate.Rare = DisplayData.Rare
      Candidate.IconPath = DisplayData.IconPath
      Candidate.BgPath = DisplayData.BgPath
      Candidate.SizeType = DisplayData.SizeType
    end
  end
end

function s_CSM_HDUI_HomesteadDecorationUI:LoadTabData()
  local Snapshot = self.Homestead:GetHouseFurnitureSnapshot(self.OpenContext.HouseID)
  if nil == Snapshot then
    return false, "Furniture snapshot unavailable"
  end
  local SlotsByArea, SlotDataByPosition = {}, {}
  local RepresentativeAreaIDByMemberID = {}
  
  local function CompareSlotOrder(A, B)
    local OrderA = self.SlotOrderByID[A.SlotId] or math.huge
    local OrderB = self.SlotOrderByID[B.SlotId] or math.huge
    if OrderA ~= OrderB then
      return OrderA < OrderB
    end
    return A.SlotId < B.SlotId
  end
  
  if self.OpenContext.EntryMode == "FixedFurniture" then
    local PositionID = self.OpenContext.PositionID
    local Placement = Snapshot.placements[PositionID]
    if nil == Placement then
      return false, "Fixed furniture position unavailable"
    end
    local Groups = self.Homestead:GetFurnitureAttachedCandidates(PositionID)
    if nil == Groups then
      return false, "Fixed furniture candidates unavailable"
    end
    local Slots, CandidatesBySlot = {}, {}
    for _, Group in ipairs(Groups) do
      self:PrepareCandidateDisplayData(Group.Candidates)
      Slots[#Slots + 1] = {
        SlotId = Group.SlotId
      }
      CandidatesBySlot[Group.SlotId] = Group.Candidates
    end
    table.sort(Slots, CompareSlotOrder)
    SlotDataByPosition[PositionID] = {CandidatesBySlot = CandidatesBySlot, Placement = Placement}
    if nil == CandidatesBySlot[self.CandidateSlotID] then
      self.CandidateSlotID = Slots[1] and Slots[1].SlotId
    end
    self.SlotsByArea, self.SlotDataByPosition = SlotsByArea, SlotDataByPosition
    self.Slots = Slots
    return true
  end
  for _, Room in ipairs(self.Rooms) do
    local RepresentativeAreaID = tonumber(Room.AreaId)
    if nil ~= RepresentativeAreaID then
      RepresentativeAreaIDByMemberID[RepresentativeAreaID] = RepresentativeAreaID
      for _, MemberAreaID in ipairs(Room.MemberAreaIds or {}) do
        MemberAreaID = tonumber(MemberAreaID)
        if nil ~= MemberAreaID then
          RepresentativeAreaIDByMemberID[MemberAreaID] = RepresentativeAreaID
        end
      end
    end
    local Slots = self.Homestead:GetHouseFurnitureSlots(Room.AreaId)
    if nil == Slots then
      return false, "Furniture slots unavailable for area " .. Room.AreaId
    end
    table.sort(Slots, CompareSlotOrder)
    SlotsByArea[Room.AreaId] = Slots
    for _, Slot in ipairs(Slots) do
      local PositionID = Slot.SlotId
      if nil == SlotDataByPosition[PositionID] then
        local Candidates = self.Homestead:GetSlotFurnitureCandidates(PositionID)
        if nil == Candidates then
          return false, "Furniture candidates unavailable for position " .. PositionID
        end
        self:PrepareCandidateDisplayData(Candidates)
        local Placement = Snapshot.placements[PositionID]
        SlotDataByPosition[PositionID] = {Candidates = Candidates, Placement = Placement}
      end
    end
  end
  if nil ~= self.OpenContext.AreaID then
    local ExplicitAreaID = tonumber(self.OpenContext.AreaID)
    local RepresentativeAreaID = nil ~= ExplicitAreaID and RepresentativeAreaIDByMemberID[ExplicitAreaID] or nil
    if nil == RepresentativeAreaID or nil == SlotsByArea[RepresentativeAreaID] then
      return false, "Decoration target does not belong to the current house"
    end
    self.OpenContext.AreaID = RepresentativeAreaID
  end
  self.SlotsByArea, self.SlotDataByPosition = SlotsByArea, SlotDataByPosition
  self.Slots = SlotsByArea[self.AreaID] or {}
  return true
end

function s_CSM_HDUI_HomesteadDecorationUI:SetTestMaxFurnitureCount(bEnabled)
  self.bTestMaxFurnitureCount = bEnabled
  if self.LoadState == "Ready" and self.PositionID then
    self:RefreshCandidates(false)
    self:NotifyStateChanged()
  end
end

function s_CSM_HDUI_HomesteadDecorationUI:SetTestSkipFurniturePreview(bEnabled)
  bEnabled = true == bEnabled
  if self.bTestSkipFurniturePreview == bEnabled then
    return
  end
  self:EndEditing()
  self.bTestSkipFurniturePreview = bEnabled
  self.TestAppliedFurniture = {}
  if self.LoadState == "Ready" then
    self.DataError = nil
    if self.PositionID then
      self:SelectPosition(self.PositionID)
    else
      self:StartEditing()
    end
  end
  self:NotifyStateChanged()
end

function s_CSM_HDUI_HomesteadDecorationUI:RefreshCandidates(bSort)
  local SlotData = self.SlotDataByPosition[self.PositionID]
  if nil == SlotData then
    self.Candidates = {}
    return false
  end
  local SourceCandidates = SlotData.Candidates
  if self.OpenContext.EntryMode == "FixedFurniture" then
    SourceCandidates = SlotData.CandidatesBySlot[self.CandidateSlotID] or {}
  end
  local Candidates = _SP.DeepCopyTable(SourceCandidates, {})
  local UsedDelta = {}
  if self.bTestSkipFurniturePreview then
    for PositionID, FurnitureID in pairs(self.TestAppliedFurniture) do
      local AppliedSlotData = self.SlotDataByPosition[PositionID]
      local Placement = AppliedSlotData and AppliedSlotData.Placement
      if Placement and Placement.furniture_id ~= FurnitureID then
        UsedDelta[Placement.furniture_id] = (UsedDelta[Placement.furniture_id] or 0) - 1
        UsedDelta[FurnitureID] = (UsedDelta[FurnitureID] or 0) + 1
      end
    end
  end
  local AppliedID = self:GetAppliedFurnitureID(self.PositionID)
  local bFixedFurniture = self.OpenContext.EntryMode == "FixedFurniture"
  local PreviousOrder = {}
  for Index, Candidate in ipairs(self.Candidates) do
    PreviousOrder[Candidate.FurnitureId] = Index
  end
  for _, Candidate in ipairs(Candidates) do
    if self.bTestMaxFurnitureCount then
      Candidate.Count = TestMaxFurnitureCount
      Candidate.TotalCount = TestMaxFurnitureCount
      Candidate.IsOwned = true
    end
    Candidate.UsedCount = math.max(Candidate.UsedCount + (UsedDelta[Candidate.FurnitureId] or 0), 0)
    Candidate.AvailableCount = math.max(Candidate.TotalCount - Candidate.UsedCount, 0)
    if not bFixedFurniture then
      Candidate.IsEquipped = Candidate.FurnitureId == AppliedID
    end
    Candidate.IsOccupied = Candidate.UsedCount > 0
  end
  table.sort(Candidates, function(A, B)
    if not bSort then
      local OrderA, OrderB = PreviousOrder[A.FurnitureId] or math.huge, PreviousOrder[B.FurnitureId] or math.huge
      if OrderA ~= OrderB then
        return OrderA < OrderB
      end
    else
      for _, Field in ipairs({"IsEquipped", "IsOwned"}) do
        if A[Field] ~= B[Field] then
          return A[Field]
        end
      end
      if A.AvailableCount > 0 ~= (B.AvailableCount > 0) then
        return A.AvailableCount > 0
      end
      if A.Rare ~= B.Rare then
        if A.Rare == nil then
          return false
        end
        if B.Rare == nil then
          return true
        end
        return A.Rare > B.Rare
      end
    end
    return A.FurnitureId < B.FurnitureId
  end)
  self.Candidates = Candidates
  return true
end

function s_CSM_HDUI_HomesteadDecorationUI:SelectCandidateSlot(SlotID)
  if not (self.LoadState == "Ready" and self:IsCurrentHouse()) or self.OpenContext.EntryMode ~= "FixedFurniture" or self.CameraState == "Moving" then
    return false
  end
  local SlotData = self.SlotDataByPosition[self.PositionID]
  if not SlotData or SlotData.CandidatesBySlot[SlotID] == nil then
    return false
  end
  if self.CandidateSlotID == SlotID then
    return true
  end
  local AppliedID = self:GetAppliedFurnitureID(self.PositionID)
  if self.bOwnPreview and "Ready" == self.CameraState and not self.Homestead:PreviewFurniture(self.PositionID, AppliedID) then
    self.Homestead:RestoreAttachmentPreview()
    return false
  end
  if self.bOwnPreview then
    self.Homestead:RestoreAttachmentPreview()
  end
  self.CandidateSlotID = SlotID
  self.SelectedFurnitureID = self:GetAppliedAttachmentFurnitureID(self.PositionID, SlotID)
  self:RefreshCandidates(true)
  self:NotifyStateChanged()
  return true
end

function s_CSM_HDUI_HomesteadDecorationUI:StartEditing()
  if self.LoadState ~= "Ready" or not self:IsCurrentHouse() then
    return false
  end
  if self.bOwnPreview then
    return true
  end
  if not self._PendingFurnitureSelection and self.SelectedFurnitureID ~= nil then
    self._PendingFurnitureSelection = {
      AreaID = self.AreaID,
      PositionID = self.PositionID,
      CandidateSlotID = self.CandidateSlotID,
      SelectedFurnitureID = self.SelectedFurnitureID
    }
  end
  local PositionID = self.OpenContext.PositionID
  if self.OpenContext.EntryMode == "Decoration" then
    local Slots = self.SlotsByArea[self.AreaID]
    if Slots then
      for _, Slot in ipairs(Slots) do
        if Slot.SlotId == self.PositionID then
          self.Slots = Slots
          local bSelected = self:SelectPosition(self.PositionID)
          self:_RestoreFurnitureSelection()
          return bSelected
        end
      end
    end
    local AreaID = Slots and self.AreaID or self.OpenContext.AreaID
    if nil == AreaID and nil ~= self.Homestead then
      local LocatedAreaID = self.Homestead:GetCurrentInteriorAreaIDByCharacterLocation()
      if nil ~= LocatedAreaID and nil ~= self.SlotsByArea[LocatedAreaID] then
        AreaID = LocatedAreaID
      end
    end
    AreaID = AreaID or self.Rooms[1] and self.Rooms[1].AreaId
    if nil == AreaID then
      return false
    end
    local bSelected = self:SelectArea(AreaID)
    self:_RestoreFurnitureSelection()
    return bSelected
  end
  local bSelected = self:SelectPosition(PositionID)
  self:_RestoreFurnitureSelection()
  return bSelected
end

function s_CSM_HDUI_HomesteadDecorationUI:_RestoreFurnitureSelection()
  local Pending = self._PendingFurnitureSelection
  if not Pending then
    return
  end
  if Pending.PositionID ~= self.PositionID or self.OpenContext.EntryMode == "Decoration" and Pending.AreaID ~= self.AreaID or self.OpenContext.EntryMode == "FixedFurniture" and Pending.CandidateSlotID ~= self.CandidateSlotID then
    self._PendingFurnitureSelection = nil
    return
  end
  local bValid = false
  for _, Candidate in ipairs(self.Candidates) do
    if Candidate.FurnitureId == Pending.SelectedFurnitureID then
      bValid = true
      break
    end
  end
  if not bValid then
    self._PendingFurnitureSelection = nil
    return
  end
  if self.CameraState == "Moving" then
    return
  end
  self._PendingFurnitureSelection = nil
  if self.bOwnPreview or self.bTestSkipFurniturePreview then
    self:SelectFurniture(Pending.SelectedFurnitureID)
  elseif self.CameraState == "Ready" then
    self.SelectedFurnitureID = Pending.SelectedFurnitureID
    self:NotifyStateChanged()
  end
end

function s_CSM_HDUI_HomesteadDecorationUI:SelectArea(AreaID)
  local Camera = self.Homestead ~= nil and self.Homestead.HomesteadCamera or nil
  local bCameraMoving = nil ~= Camera and (Camera.bMoving == true or nil ~= Camera.MoveSlotID or nil ~= Camera.TransitionID)
  _SP.Logger.Log(string.format("[HomesteadDecorationUI] SelectArea request AreaID=%s CurrentAreaID=%s CameraState=%s bCameraMoving=%s", tostring(AreaID), tostring(self.AreaID), tostring(self.CameraState), tostring(bCameraMoving)))
  if self.CameraState == "Moving" and not bCameraMoving then
    self.CameraState = "Ready"
    self.CameraPositionID = nil
    _SP.Logger.LogWarn("[HomesteadDecorationUI] stale Moving state reset before SelectArea")
  end
  if not ("Ready" == self.LoadState and self:IsCurrentHouse()) or self.OpenContext.EntryMode ~= "Decoration" or self.CameraState == "Moving" then
    _SP.Logger.LogWarn(string.format("[HomesteadDecorationUI] SelectArea rejected AreaID=%s LoadState=%s CameraState=%s", tostring(AreaID), tostring(self.LoadState), tostring(self.CameraState)))
    return false
  end
  local Slots = self.SlotsByArea[AreaID]
  if nil == Slots then
    return false
  end
  if 0 == #Slots then
    self:EndEditing()
    self.AreaID, self.Slots, self.Candidates = AreaID, Slots, {}
    self.PositionID, self.SelectedFurnitureID = nil, nil
    self:NotifyStateChanged()
    return true
  end
  local bSwitchRoom = self.AreaID ~= AreaID
  self.AreaID, self.Slots = AreaID, Slots
  return self:SelectPosition(Slots[1].SlotId, bSwitchRoom)
end

function s_CSM_HDUI_HomesteadDecorationUI:SelectPosition(PositionID, bSwitchRoom)
  local Camera = self.Homestead ~= nil and self.Homestead.HomesteadCamera or nil
  local bCameraMoving = nil ~= Camera and (Camera.bMoving == true or nil ~= Camera.MoveSlotID or nil ~= Camera.TransitionID)
  _SP.Logger.Log(string.format("[HomesteadDecorationUI] SelectPosition request PositionID=%s AreaID=%s CameraState=%s bCameraMoving=%s", tostring(PositionID), tostring(self.AreaID), tostring(self.CameraState), tostring(bCameraMoving)))
  if self.CameraState == "Moving" and not bCameraMoving then
    self.CameraState = "Ready"
    self.CameraPositionID = nil
    _SP.Logger.LogWarn("[HomesteadDecorationUI] stale Moving state reset before SelectPosition")
  end
  if not ("Ready" == self.LoadState and self:IsCurrentHouse()) or self.CameraState == "Moving" then
    return false
  end
  if self.OpenContext.EntryMode == "FixedFurniture" then
    if PositionID ~= self.OpenContext.PositionID then
      return false
    end
  else
    local bValid = false
    for _, Slot in ipairs(self.Slots) do
      if Slot.SlotId == PositionID then
        bValid = true
        break
      end
    end
    if not bValid then
      return false
    end
  end
  if self.bOwnPreview and self.PositionID == PositionID and self.CameraState == "Ready" then
    self:_ApplySlotHighlight(PositionID)
    return true
  end
  local PreviousPosition = self.PositionID
  self.PositionID = PositionID
  if not self:RefreshCandidates(true) then
    self.PositionID = PreviousPosition
    return false
  end
  self.SelectedFurnitureID = self.OpenContext.EntryMode == "FixedFurniture" and self:GetAppliedAttachmentFurnitureID(PositionID) or self:GetAppliedFurnitureID(PositionID)
  local AppliedFurnitureID = self:GetAppliedFurnitureID(PositionID)
  local bHasCameraConfig = self.Homestead ~= nil and true == self.Homestead:HasDecorationSlotCameraConfig(PositionID)
  if not bHasCameraConfig then
    self:_ApplySlotHighlight(PositionID)
    self.CameraPositionID = nil
    self.CameraState = "Ready"
    self.DataError = nil
    self:NotifyStateChanged()
    return true
  end
  self:_ApplySlotHighlight(PositionID)
  if self.bTestSkipFurniturePreview then
    self.DataError = nil
    self:NotifyStateChanged()
    return true
  end
  if not self.CameraStartedBindID then
    self.CameraStartedBindID = self.Homestead:RegisterCameraMoveStartedDelegate(self, self.OnCameraStarted)
    self.CameraFinishedBindID = self.Homestead:RegisterCameraMoveFinishedDelegate(self, self.OnCameraFinished)
    self.PreviewChangedBindID = self.Homestead:RegisterFurniturePreviewChangedDelegate(self, self.OnPreviewChanged)
  end
  local bAccepted
  self.CameraState = "Moving"
  self.CameraPositionID = PositionID
  self.DataError = nil
  if self.bOwnPreview then
    if bSwitchRoom then
      bAccepted = self.Homestead:SwitchFurniturePreviewRoom(self.AreaID, PositionID)
    else
      bAccepted = self.Homestead:SwitchFurniturePreviewSlot(PositionID, {})
    end
  elseif nil == self.Homestead:GetFurniturePreviewState() then
    if self.OpenContext.EntryMode == "Decoration" then
      self.CameraPositionID = self.Slots[1].SlotId
      self.bOwnPreview = true
      bAccepted = self.Homestead:BeginFurniturePreviewSession(self.AreaID, true, self.CameraPositionID)
      if not bAccepted then
        self.bOwnPreview = false
      end
    elseif self.Homestead:InitHomesteadCamera() then
      self.bOwnCamera = true
      local HomeDecoration = self.HomeDecoration
      local bWasRuntimeEditState = nil ~= HomeDecoration and true == HomeDecoration:IsRuntimeEditState()
      if nil ~= HomeDecoration and HomeDecoration:EnterRuntimeEditState() then
        self.bOwnRuntimeEditState = not bWasRuntimeEditState
        self.bOwnPreview = true
        if IsPositiveID(AppliedFurnitureID) then
          bAccepted = self.Homestead:PreviewFurniture(PositionID, AppliedFurnitureID)
        else
          bAccepted = true
        end
      else
        bAccepted = false
        self.bOwnCamera = false
        self.Homestead:ReleaseHomesteadCamera()
      end
      bAccepted = bAccepted and self.Homestead:MoveCameraToSlot(PositionID, true)
    end
  end
  if not bAccepted then
    if self.OpenContext.EntryMode == "FixedFurniture" and (self.bOwnRuntimeEditState or self.bOwnCamera or self.bOwnPreview) then
      self:EndEditing()
    end
    self.CameraPositionID = nil
    self.CameraState = "Ready"
    self.DataError = nil
    _SP.Logger.LogWarn(string.format("[HomesteadDecorationUI] camera move rejected; keep UI-only selection PositionID=%s", tostring(PositionID)))
    self:NotifyStateChanged()
    return true
  end
  self:NotifyStateChanged()
  return true == bAccepted and self.CameraState ~= "Failed"
end

function s_CSM_HDUI_HomesteadDecorationUI:OnCameraStarted(PositionID)
  if self.bOwnPreview and PositionID == self.CameraPositionID then
    self.CameraState = "Moving"
    self:NotifyStateChanged()
  end
end

function s_CSM_HDUI_HomesteadDecorationUI:OnCameraFinished(PositionID, bSuccess)
  _SP.Logger.Log(string.format("[HomesteadDecorationUI] OnCameraFinished PositionID=%s bSuccess=%s ExpectedPositionID=%s CameraState=%s", tostring(PositionID), tostring(bSuccess), tostring(self.CameraPositionID), tostring(self.CameraState)))
  if not self.bOwnPreview or self.CameraState ~= "Moving" or self.CameraPositionID == nil then
    _SP.Logger.LogWarn("[HomesteadDecorationUI] ignore stale camera finished callback")
    return
  end
  if not bSuccess then
    self:EndEditing()
    self.CameraState = "Failed"
    self.DataError = "Furniture camera move failed"
  elseif PositionID ~= self.PositionID then
    self.CameraPositionID = self.PositionID
    local bAccepted = self.Homestead:SwitchFurniturePreviewSlot(self.PositionID, {})
    if not bAccepted then
      self:EndEditing()
      self.CameraState = "Failed"
      self.DataError = "Furniture camera move rejected"
    end
  elseif IsPositiveID(self:GetAppliedFurnitureID(PositionID)) and not self.Homestead:PreviewFurniture(PositionID, self:GetAppliedFurnitureID(PositionID)) then
    self:EndEditing()
    self.CameraState = "Failed"
    self.DataError = "Furniture model restore failed"
  else
    self.CameraState = "Ready"
    self.DataError = nil
  end
  _SP.Logger.Log(string.format("[HomesteadDecorationUI] OnCameraFinished handled PositionID=%s CameraState=%s bOwnPreview=%s", tostring(PositionID), tostring(self.CameraState), tostring(self.bOwnPreview)))
  self:_RestoreFurnitureSelection()
  self:NotifyStateChanged()
end

function s_CSM_HDUI_HomesteadDecorationUI:SelectFurniture(FurnitureID)
  if self.LoadState ~= "Ready" or not self:IsCurrentHouse() then
    return false
  end
  if not self.bTestSkipFurniturePreview and ("Ready" ~= self.CameraState or not self.bOwnPreview) then
    return false
  end
  local bValid = false
  for _, Candidate in ipairs(self.Candidates) do
    if Candidate.FurnitureId == FurnitureID then
      bValid = true
      break
    end
  end
  if not bValid then
    return false
  end
  if self.SelectedFurnitureID == FurnitureID then
    return true
  end
  if not self.bTestSkipFurniturePreview then
    local bAccepted
    if self.OpenContext.EntryMode == "FixedFurniture" then
      bAccepted = self.Homestead:PreviewAttachmentContent(self.PositionID, self:GetAppliedFurnitureID(self.PositionID), self.CandidateSlotID, FurnitureID)
    else
      bAccepted = self.Homestead:PreviewFurniture(self.PositionID, FurnitureID)
    end
    if not bAccepted then
      return false
    end
  end
  if self.SelectedFurnitureID ~= FurnitureID then
    self.SelectedFurnitureID = FurnitureID
    self:NotifyStateChanged()
  end
  return true
end

function s_CSM_HDUI_HomesteadDecorationUI:OnPreviewChanged(PositionID, SlotPath, FurnitureID, bSuccess)
  if self.bOwnPreview and PositionID == self.PositionID and 0 == #SlotPath and bSuccess and FurnitureID ~= self.SelectedFurnitureID then
    self.SelectedFurnitureID = FurnitureID
    self:NotifyStateChanged()
  end
end

function s_CSM_HDUI_HomesteadDecorationUI:CanSaveSelected()
  if self.LoadState ~= "Ready" or not self:IsCurrentHouse() then
    return false
  end
  if not self.bTestSkipFurniturePreview and ("Ready" ~= self.CameraState or not self.bOwnPreview) then
    return false
  end
  for _, Candidate in ipairs(self.Candidates) do
    if Candidate.FurnitureId == self.SelectedFurnitureID then
      return not Candidate.IsEquipped and Candidate.AvailableCount > 0
    end
  end
  return false
end

function s_CSM_HDUI_HomesteadDecorationUI:SaveSelected()
  if not (self.PositionID and self:RefreshCandidates(false)) or not self:CanSaveSelected() then
    return false
  end
  local bAccepted
  self.Homestead:TrackDataReport_HouseInterior_HouseDecorateSave(self.PositionID, self.SelectedFurnitureID)
  if self.bTestSkipFurniturePreview then
    bAccepted = true
  elseif self.OpenContext.EntryMode == "FixedFurniture" then
    bAccepted = self.Homestead:ReplaceHouseFurniture(self.PositionID, {
      self.CandidateSlotID
    }, self.SelectedFurnitureID)
  else
    bAccepted = self.Homestead:SaveHouseFurniture(self.PositionID, self.SelectedFurnitureID)
  end
  if not bAccepted then
    self.DataError = "Furniture save request rejected"
    self:NotifyStateChanged()
    return false
  end
  if self.bTestSkipFurniturePreview and self.OpenContext.EntryMode ~= "FixedFurniture" then
    self.TestAppliedFurniture[self.PositionID] = self.SelectedFurnitureID
  end
  self.DataError = nil
  self:RefreshCandidates(false)
  self:NotifyStateChanged()
  return true
end

function s_CSM_HDUI_HomesteadDecorationUI:EndEditing()
  self._PendingFurnitureSelection = nil
  self:_ClearSlotHighlight()
  if self.CameraStartedBindID then
    self.Homestead:UnRegisterCameraMoveStartedDelegate(self.CameraStartedBindID)
    self.CameraStartedBindID = nil
  end
  if self.CameraFinishedBindID then
    self.Homestead:UnRegisterCameraMoveFinishedDelegate(self.CameraFinishedBindID)
    self.CameraFinishedBindID = nil
  end
  if self.PreviewChangedBindID then
    self.Homestead:UnRegisterFurniturePreviewChangedDelegate(self.PreviewChangedBindID)
    self.PreviewChangedBindID = nil
  end
  local bSuccess = true
  if self.bOwnPreview then
    self.bOwnPreview = false
    bSuccess = self.Homestead:EndFurniturePreviewSession()
  end
  if self.bOwnRuntimeEditState then
    self.bOwnRuntimeEditState = false
    local HomeDecoration = self.HomeDecoration
    if nil ~= HomeDecoration then
      HomeDecoration:ExitRuntimeEditState()
    end
  end
  if self.bOwnCamera then
    self.bOwnCamera = false
    self.Homestead:ReleaseHomesteadCamera()
  end
  self.CameraPositionID = nil
  self.CameraState = "Idle"
  return bSuccess
end

function s_CSM_HDUI_HomesteadDecorationUI:OnClear(waitingList)
  self:ResetOpenContext()
end

function s_CSM_HDUI_HomesteadDecorationUI:OnUnInitialize()
  self:ResetOpenContext()
  self.StateChangedDelegate:RemoveAll()
  self.StateChangedDelegate = nil
  self.HandleProxy = nil
end

return s_CSM_HDUI_HomesteadDecorationUI
