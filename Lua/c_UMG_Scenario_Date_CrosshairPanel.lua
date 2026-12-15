local c_UMG_Scenario_Date_CrosshairPanel = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")
local ZeroFVector2D = UE.FVector2D(0, 0)
local ViewportPosition = UE.FVector2D(0, 0)
local PixelPosition = UE.FVector2D(0, 0)
local TrackPointCenterLocalPosition = UE.FVector2D(0, 0)

function c_UMG_Scenario_Date_CrosshairPanel:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_Date_CrosshairPanel:OnInitialize")
  local InputBindingInfo = {LogicKey = "LK_None"}
  _SP.UIManager:RegisterUIInputBinding(self.ControllerID, InputBindingInfo)
end

function c_UMG_Scenario_Date_CrosshairPanel:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_Date_CrosshairPanel:OnUnInitialize")
  self:CloseScenarioWidget()
end

function c_UMG_Scenario_Date_CrosshairPanel:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_Date_CrosshairPanel:OnShow")
  self.bClosing = false
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if not self.OnCoreTickHandle then
    self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
  if not self.ScenarioUISys then
    self.ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  end
  self:OnInputDeviceChanged(self.CurInputDevice or _SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_Scenario_Date_CrosshairPanel:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_Scenario_Date_CrosshairPanel:RefreshScenarioDialogueBindKeyState()
  local ScenarioUISys = self.ScenarioUISys
  if not ScenarioUISys and self.ParentSubModule and self.ParentSubModule.SubSystems then
    ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
    self.ScenarioUISys = ScenarioUISys
  end
  if not (ScenarioUISys and ScenarioUISys.GetScenarioDialogue) or type(ScenarioUISys.GetScenarioDialogue) ~= "function" then
    return
  end
  local ScenarioDialogue = ScenarioUISys:GetScenarioDialogue(ScenarioUISys.nowScenarioType)
  if not (ScenarioDialogue and ScenarioDialogue.RefreshBindKeyState) or "function" ~= type(ScenarioDialogue.RefreshBindKeyState) then
    return
  end
  ScenarioDialogue:RefreshBindKeyState()
end

function c_UMG_Scenario_Date_CrosshairPanel:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_Date_CrosshairPanel:OnOpenScenarioWidget")
  self.CurInputDevice = _SP.GameSettingSystem:GetCurrentInputDevice()
  self.CurFocusTrackID = nil
  self.bPOVUIHiddenByFOV = false
  self.bClosing = false
  self.bTrackPointInteractionLocked = false
  self.bIsGamepadCrosshairSnapped = false
  if not self.TrackPanel then
    self.TrackIDMap = {}
    local TrackPanelParams = {
      WidgetName = "UMG_Scenario_Date_TrackPanel",
      WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_NavigationTrack/UMG_Navigation_TrackPanel.UMG_Navigation_TrackPanel_C",
      ParentController = self,
      ParentControllerWidgetBP = self.WidgetBP,
      NamedSlot = "Slot_NavigationPointContent"
    }
    self.TrackPanel = _SP.MakeClass("Module/CommonSubModule/SubModule_POVUIKit/Trait/lt_Common_POVUIKit_TrackPanel").New(TrackPanelParams)
    local CrosshairParam = {
      ParentController = self,
      ParentControllerWidgetBP = self.WidgetBP,
      CrosshairControllerPath = "Module/CommonSubModule/SubModule_POVUIKit/Controller/c_UMG_POVUIKit_Crosshair",
      CrosshairWidgetBP = self.WidgetBP.UMG_Crosshair,
      ParentTrackPanel = self.TrackPanel,
      InteractionButton = "Btn_Interaction"
    }
    self.Crosshair = _SP.MakeClass("Module/CommonSubModule/SubModule_POVUIKit/Trait/lt_Common_POVUIKit_Crosshair").New(CrosshairParam)
    self.CrosshairController = self.Crosshair:GetCrosshairController()
    self.TrackPointManager = _SP.MakeClass("Module/CommonSubModule/SubModule_POVUIKit/Trait/lt_Common_POVUIKit_TrackPoint").New(self, self.TrackPanel)
    self.TrackPointManager:BindOnTrackPointCreated(self, self.OnTrackPointCreated)
    if self.CrosshairController then
      self.OnInteractionHandle = self.CrosshairController:RegisterOnInteractionTriggered(self, self.OnTrackPointInteraction)
    end
    self.CanvasSlot_Crosshair = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.UMG_Crosshair)
    self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  else
    self:ClearAllTrackPoints()
  end
  local MaxX, MaxY = self:GetMaxSize()
  self.CanvasSlot_Crosshair:SetPosition(UE.FVector2D(MaxX / 2, MaxY / 2))
  self.DesiredCrosshairPosition = UE.FVector2D(MaxX / 2, MaxY / 2)
  self.SnapDistance = 180
  self:OnInputDeviceChanged(self.CurInputDevice)
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if not self.OnCoreTickHandle then
    self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
  local CommonIn = self.WidgetBP.Common_In
  if CommonIn then
    self.WidgetBP:PlayAnimation(CommonIn)
  else
    _SP.Logger.LogWarn("c_UMG_Scenario_Date_CrosshairPanel:OnOpenScenarioWidget Common_In not found")
  end
  if not self.ScenarioUISys then
    self.ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  end
  if self.ScenarioUISys then
    self.ScenarioUISys:RegisterCrosshairPanel(self)
  end
  if OpenData and _SP.SPUtil.CountTableNum(OpenData) > 0 then
    self:CreateTrackPointsFromOpenData(OpenData)
  end
  self:RefreshScenarioDialogueBindKeyState()
end

function c_UMG_Scenario_Date_CrosshairPanel:CreateTrackPointsFromOpenData(OpenData)
  local IncomingScenarioInstanceID = OpenData[1]
  local IncomingPOVInfo = OpenData[2]
  self.ScenarioInstanceID = IncomingScenarioInstanceID
  self.POVInfo = IncomingPOVInfo
  self.OptionRecord = OpenData[3]
  self.ScenarioPlayer = OpenData[4]
  self.OnPlayerChooseCallback = OpenData[5]
  if not self.POVInfo or not self.POVInfo.UIParams then
    _SP.Logger.LogError("c_UMG_Scenario_Date_CrosshairPanel:CreateTrackPointsFromOpenData POVInfo or UIParams is nil")
    return
  end
  local ScenarioPlayerManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UScenarioPlayerManager.StaticClass())
  if not ScenarioPlayerManager then
    _SP.Logger.LogError("c_UMG_Scenario_Date_CrosshairPanel:CreateTrackPointsFromOpenData ScenarioPlayerManager is nil")
    return
  end
  local ClapperTransform = ScenarioPlayerManager:GetClapperTransform(self.ScenarioInstanceID)
  if not ClapperTransform then
    _SP.Logger.LogError("c_UMG_Scenario_Date_CrosshairPanel:CreateTrackPointsFromOpenData ClapperTransform is nil for ScenarioInstanceID: %s", tostring(self.ScenarioInstanceID))
    return
  end
  local UIParams = self.POVInfo.UIParams
  local SelectedIndexList = self.POVInfo.SelectedIndex
  if not UIParams or 0 == #UIParams then
    _SP.Logger.LogWarn("c_UMG_Scenario_Date_CrosshairPanel:CreateTrackPointsFromOpenData UIParams is empty")
    return
  end
  local TrackPointParamArray = {}
  local OrderedEntries = {}
  local CurrentGroupMap = {}
  local CurrentGroupItemMap = {}
  if not self.ScenarioUISys and self.ParentSubModule and self.ParentSubModule.SubSystems then
    self.ScenarioUISys = self.ParentSubModule.SubSystems.ScenarioUISys
  end
  if not self.ScenarioUISys or not self.ScenarioUISys.GetScenarioPOVRandomGroupMap then
    _SP.Logger.LogError("c_UMG_Scenario_Date_CrosshairPanel:CreateTrackPointsFromOpenData ScenarioUISys is nil")
    return
  end
  local RandomGroupMap = self.ScenarioUISys:GetScenarioPOVRandomGroupMap(self.ScenarioInstanceID)
  if not RandomGroupMap then
    _SP.Logger.LogError("c_UMG_Scenario_Date_CrosshairPanel:CreateTrackPointsFromOpenData RandomGroupMap is nil")
    return
  end
  for Index, SingleUIParam in ipairs(UIParams) do
    local NodeID = tonumber(SingleUIParam.NodeID)
    local RandomGroupID = SingleUIParam.RandomGroupID
    local bHasRandomGroup = nil ~= RandomGroupID and "" ~= RandomGroupID
    local bAlreadyInteracted = self.OptionRecord and NodeID and self.OptionRecord[NodeID]
    local GroupKey = bHasRandomGroup and tostring(RandomGroupID) or nil
    local ExistingGroupState = GroupKey and RandomGroupMap[GroupKey] or nil
    local bIncludeCandidate = not bAlreadyInteracted or nil ~= ExistingGroupState
    if bIncludeCandidate then
      local InteractionID = SelectedIndexList and SelectedIndexList[Index] or Index
      local RelativeLocation = UE.FVector(tonumber(SingleUIParam.LocationX) or 0, tonumber(SingleUIParam.LocationY) or 0, tonumber(SingleUIParam.LocationZ) or 0)
      local WorldLocation = UE.UKismetMathLibrary.TransformLocation(ClapperTransform, RelativeLocation)
      local TrackPointParam = {
        WidgetName = SingleUIParam.WidgetName or "UMG_Scenario_Date_TrackPoint",
        WindowLayer = SingleUIParam.WindowLayer or UE.ESPGameUIWindowLayer.LayerDefault,
        WidgetPath = SingleUIParam.WidgetPath or "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_NavigationTrack/UMG_NavigationTrack_Date.UMG_NavigationTrack_Date_C",
        ZOrder = SingleUIParam.ZOrder or 0,
        LuaFile = SingleUIParam.LuaFile or "Module/CommonSubModule/SubModule_Scenario/DynamicController/c_UMG_Scenario_Date_TrackPoint",
        WorldLocation = WorldLocation,
        InteractionID = InteractionID,
        InteractionButton = SingleUIParam.InteractionButton or "Btn_Interaction",
        NodeID = SingleUIParam.NodeID,
        IsExitNode = SingleUIParam.IsExitNode,
        RandomGroupID = RandomGroupID,
        HideArrow = SingleUIParam.HideArrow,
        ParentCrosshairPanel = self
      }
      if bHasRandomGroup then
        local GroupState = CurrentGroupMap[GroupKey]
        if not GroupState then
          GroupState = ExistingGroupState
          if not GroupState then
            GroupState = {
              RandomGroupID = RandomGroupID,
              Items = {},
              UsedItemMap = {},
              LastItemIndex = nil,
              ClickCount = 0
            }
          else
            local ExistingItemMap = {}
            for _, ExistingItem in ipairs(GroupState.Items or {}) do
              ExistingItemMap[ExistingItem.ItemIndex] = ExistingItem
            end
            GroupState.Items = {}
            CurrentGroupItemMap[GroupKey] = ExistingItemMap
          end
          GroupState.RandomGroupID = RandomGroupID
          GroupState.DisplayParam = TrackPointParam
          CurrentGroupMap[GroupKey] = GroupState
          OrderedEntries[#OrderedEntries + 1] = GroupState
        end
        local ItemIndex = nil ~= NodeID and "Node:" .. tostring(NodeID) or "Index:" .. tostring(Index)
        local ExistingItem = CurrentGroupItemMap[GroupKey] and CurrentGroupItemMap[GroupKey][ItemIndex] or nil
        if ExistingItem then
          ExistingItem.NodeID = NodeID
          ExistingItem.SelectedIndex = InteractionID
          ExistingItem.TrackPointParam = TrackPointParam
          GroupState.Items[#GroupState.Items + 1] = ExistingItem
        else
          GroupState.Items[#GroupState.Items + 1] = {
            ItemIndex = ItemIndex,
            NodeID = NodeID,
            SelectedIndex = InteractionID,
            TrackPointParam = TrackPointParam
          }
        end
      else
        OrderedEntries[#OrderedEntries + 1] = {TrackPointParam = TrackPointParam}
      end
    else
      _SP.Logger.Log("c_UMG_Scenario_Date_CrosshairPanel:CreateTrackPointsFromOpenData skip already interacted NodeID: %s", tostring(NodeID))
    end
  end
  for GroupKey, GroupState in pairs(CurrentGroupMap) do
    RandomGroupMap[GroupKey] = GroupState
  end
  self.ScenarioUISys:SetScenarioPOVRandomGroupMap(self.ScenarioInstanceID, RandomGroupMap)
  for _, Entry in ipairs(OrderedEntries) do
    if Entry.Items then
      if #Entry.Items > 0 then
        local RepresentativeParam = Entry.DisplayParam or Entry.Items[1].TrackPointParam
        RepresentativeParam.RandomGroupID = Entry.RandomGroupID
        TrackPointParamArray[#TrackPointParamArray + 1] = RepresentativeParam
      end
    else
      TrackPointParamArray[#TrackPointParamArray + 1] = Entry.TrackPointParam
    end
  end
  if #TrackPointParamArray > 0 then
    _SP.Logger.Log("c_UMG_Scenario_Date_CrosshairPanel:CreateTrackPointsFromOpenData creating %d TrackPoints", #TrackPointParamArray)
    self.TrackPointManager:BatchCreate(TrackPointParamArray)
  end
end

function c_UMG_Scenario_Date_CrosshairPanel:MoveCrosshair(AxisValue)
  local CurDesired = self.DesiredCrosshairPosition or self.CanvasSlot_Crosshair:GetPosition()
  local MaxX, MaxY = self:GetMaxSize()
  local DesiredX = math.max(math.min(CurDesired.X + AxisValue.X, MaxX), 0)
  local DesiredY = math.max(math.min(CurDesired.Y + -AxisValue.Y, MaxY), 0)
  self.DesiredCrosshairPosition = UE.FVector2D(DesiredX, DesiredY)
  if not self.CurFocusTrackID then
    self.CanvasSlot_Crosshair:SetPosition(self.DesiredCrosshairPosition)
  end
  local CrosshairGeometry = self.WidgetBP.UMG_Crosshair.Overlay_Center:GetCachedGeometry()
  UE.USlateBlueprintLibrary.LocalToViewport(_SP.GetWorld(), CrosshairGeometry, ZeroFVector2D, PixelPosition, ViewportPosition)
  self:MoveCamera(AxisValue)
end

function c_UMG_Scenario_Date_CrosshairPanel:MoveCamera(AxisValue)
end

function c_UMG_Scenario_Date_CrosshairPanel:ClearAllTrackPoints()
  if self.CurFocusTrackID then
    local FocusInstance = self.TrackPointManager and self.TrackPointManager:GetInstanceByTrackID(self.CurFocusTrackID) or nil
    if FocusInstance and FocusInstance.Controller and FocusInstance.Controller.SetGamepadHovered then
      FocusInstance.Controller:SetGamepadHovered(false)
    end
    self.CurFocusTrackID = nil
    self.bIsGamepadCrosshairSnapped = false
    if self.CrosshairController then
      self.CrosshairController:ClearOverlappingTrackPointParams()
    end
    if self.Crosshair then
      self.Crosshair:StopEffect("Hover_In")
    end
  end
  if self.TrackPointManager then
    self.TrackPointManager:RemoveAll()
  end
  self.TrackIDMap = {}
  self.PendingInteraction = nil
  self.bTrackPointInteractionLocked = false
end

function c_UMG_Scenario_Date_CrosshairPanel:DeferTrackPointInteraction(InteractionID, Params)
  if self.bClosing or self.bTrackPointInteractionLocked or not self:IsWidgetBPValid() then
    _SP.Logger.Log("c_UMG_Scenario_Date_CrosshairPanel:DeferTrackPointInteraction skipped, InteractionID: %s", tostring(InteractionID))
    return
  end
  self.PendingInteraction = {InteractionID = InteractionID, Params = Params}
end

function c_UMG_Scenario_Date_CrosshairPanel:ClearPendingTrackPointInteraction(TrackID, InteractionID)
  local Pending = self.PendingInteraction
  if not Pending or not Pending.Params then
    return
  end
  if Pending.Params.TrackID == TrackID or Pending.InteractionID == InteractionID then
    _SP.Logger.Log("c_UMG_Scenario_Date_CrosshairPanel:ClearPendingTrackPointInteraction TrackID: %s, InteractionID: %s", tostring(TrackID), tostring(InteractionID))
    self.PendingInteraction = nil
  end
end

function c_UMG_Scenario_Date_CrosshairPanel:IsWidgetBPValid()
  return self.WidgetBP and self.WidgetBP:IsValid()
end

function c_UMG_Scenario_Date_CrosshairPanel:OnCoreTick(DeltaTime)
  if self.PendingInteraction then
    local Pending = self.PendingInteraction
    self.PendingInteraction = nil
    if self.bClosing or self.bTrackPointInteractionLocked or not self:IsWidgetBPValid() then
      _SP.Logger.Log("c_UMG_Scenario_Date_CrosshairPanel:OnCoreTick drop pending interaction, InteractionID: %s", tostring(Pending.InteractionID))
      return
    end
    self:OnTrackPointInteraction(Pending.InteractionID, Pending.Params)
    return
  end
  if 2 == self.CurInputDevice then
    self:CheckCrosshairInTrackPointArea()
    self:TrySnapToTrackPoint()
  end
end

function c_UMG_Scenario_Date_CrosshairPanel:CheckCrosshairInTrackPointArea()
  if 2 ~= self.CurInputDevice then
    return
  end
  if not self.TrackPointManager then
    return
  end
  local AllInstances = self.TrackPointManager:GetAllInstances()
  if not AllInstances then
    return
  end
  local HitTrackID
  local CanvasGeometry = self.WidgetBP.CanvasPanel_Crosshair:GetCachedGeometry()
  local DesiredPos = self.DesiredCrosshairPosition or self.CanvasSlot_Crosshair:GetPosition()
  local MinDistance = self.SnapDistance
  for TrackID, Instance in pairs(AllInstances) do
    if Instance.WidgetBP and Instance.WidgetBP:IsValid() then
      local TrackGeometry = Instance.WidgetBP:GetCachedGeometry()
      local TrackLocalSize = UE.USlateBlueprintLibrary.GetLocalSize(TrackGeometry)
      TrackPointCenterLocalPosition.X = TrackLocalSize.X / 2
      TrackPointCenterLocalPosition.Y = TrackLocalSize.Y / 2
      local TrackAbsCenter = UE.USlateBlueprintLibrary.LocalToAbsolute(TrackGeometry, TrackPointCenterLocalPosition)
      local TrackCanvasPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(CanvasGeometry, TrackAbsCenter)
      local DX = DesiredPos.X - TrackCanvasPos.X
      local DY = DesiredPos.Y - TrackCanvasPos.Y
      local Distance = math.sqrt(DX * DX + DY * DY)
      if MinDistance > Distance then
        MinDistance = Distance
        HitTrackID = TrackID
      end
    end
  end
  if HitTrackID ~= self.CurFocusTrackID then
    local PrevFocusTrackID = self.CurFocusTrackID
    self.CurFocusTrackID = HitTrackID
    if PrevFocusTrackID then
      local PrevInstance = self.TrackPointManager:GetInstanceByTrackID(PrevFocusTrackID)
      if PrevInstance and PrevInstance.Controller and PrevInstance.Controller.SetGamepadHovered then
        PrevInstance.Controller:SetGamepadHovered(false)
      end
      self.bIsGamepadCrosshairSnapped = false
      if self.CrosshairController then
        self.CrosshairController:ClearOverlappingTrackPointParams()
      end
      if self.Crosshair then
        self.Crosshair:StopEffect("Hover_In")
        self.Crosshair:PlayEffect("Hover_Out")
      end
    end
    if HitTrackID then
      self.bIsGamepadCrosshairSnapped = true
      local Instance = self.TrackPointManager:GetInstanceByTrackID(HitTrackID)
      if Instance then
        if Instance.Controller and Instance.Controller.SetGamepadHovered then
          Instance.Controller:SetGamepadHovered(true)
        end
        if self.CrosshairController then
          self.CrosshairController:SetOverlappingTrackPointParams({
            TrackID = Instance.TrackID,
            InteractionID = Instance.InteractionID
          })
        end
      end
      if self.Crosshair then
        self.Crosshair:StopEffect("Hover_Out")
        self.Crosshair:PlayEffect("Hover_In")
      end
    end
  end
end

function c_UMG_Scenario_Date_CrosshairPanel:TrySnapToTrackPoint()
  if not self.CurFocusTrackID then
    if self.DesiredCrosshairPosition then
      self.CanvasSlot_Crosshair:SetPosition(self.DesiredCrosshairPosition)
    end
    return
  end
  local Instance = self.TrackPointManager:GetInstanceByTrackID(self.CurFocusTrackID)
  if not (Instance and Instance.WidgetBP) or not Instance.WidgetBP:IsValid() then
    return
  end
  local TrackGeometry = Instance.WidgetBP:GetCachedGeometry()
  local TrackLocalSize = UE.USlateBlueprintLibrary.GetLocalSize(TrackGeometry)
  TrackPointCenterLocalPosition.X = TrackLocalSize.X / 2
  TrackPointCenterLocalPosition.Y = TrackLocalSize.Y / 2
  local TrackAbsCenter = UE.USlateBlueprintLibrary.LocalToAbsolute(TrackGeometry, TrackPointCenterLocalPosition)
  local CanvasGeometry = self.WidgetBP.CanvasPanel_Crosshair:GetCachedGeometry()
  local TrackCanvasPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(CanvasGeometry, TrackAbsCenter)
  self.CanvasSlot_Crosshair:SetPosition(TrackCanvasPos)
end

function c_UMG_Scenario_Date_CrosshairPanel:OnTrackPointCreated(TrackID, Instance)
  _SP.Logger.Log("c_UMG_Scenario_Date_CrosshairPanel:OnTrackPointCreated TrackID: %d, InteractionID: %s", TrackID, tostring(Instance.InteractionID))
  if Instance.InteractionID ~= nil then
    self.TrackIDMap[Instance.InteractionID] = TrackID
  end
end

function c_UMG_Scenario_Date_CrosshairPanel:SelectRandomGroupItem(RandomGroupID)
  if nil == RandomGroupID or "" == RandomGroupID or not self.ScenarioUISys then
    return nil
  end
  local RandomGroupMap = self.ScenarioUISys:GetScenarioPOVRandomGroupMap(self.ScenarioInstanceID)
  local GroupState = RandomGroupMap and RandomGroupMap[tostring(RandomGroupID)]
  if not (GroupState and GroupState.Items) or 0 == #GroupState.Items then
    return nil
  end
  GroupState.UsedItemMap = GroupState.UsedItemMap or {}
  GroupState.ClickCount = GroupState.ClickCount or 0
  local CandidateItems = {}
  local bFirstRound = GroupState.ClickCount < #GroupState.Items
  for _, Item in ipairs(GroupState.Items) do
    if bFirstRound then
      if not GroupState.UsedItemMap[Item.ItemIndex] then
        CandidateItems[#CandidateItems + 1] = Item
      end
    elseif 1 == #GroupState.Items or Item.ItemIndex ~= GroupState.LastItemIndex then
      CandidateItems[#CandidateItems + 1] = Item
    end
  end
  if 0 == #CandidateItems then
    for _, Item in ipairs(GroupState.Items) do
      CandidateItems[#CandidateItems + 1] = Item
    end
  end
  local SelectedItem = CandidateItems[_SP.Random(1, #CandidateItems)]
  GroupState.ClickCount = GroupState.ClickCount + 1
  if bFirstRound then
    GroupState.UsedItemMap[SelectedItem.ItemIndex] = true
  end
  GroupState.LastItemIndex = SelectedItem.ItemIndex
  self.ScenarioUISys:SetScenarioPOVRandomGroupMap(self.ScenarioInstanceID, RandomGroupMap)
  return SelectedItem
end

function c_UMG_Scenario_Date_CrosshairPanel:OnKeyHappened_UIManager(IsPressed, UIInputEvent)
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
    return false
  end
  if not self:IsWidgetBPValid() or not self.WidgetBP:IsVisible() then
    return false
  end
  if IsPressed and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A then
    if self.CurFocusTrackID and self.CrosshairController then
      self.CrosshairController:OnInteractionButtonClicked()
    end
    return true
  end
  return false
end

function c_UMG_Scenario_Date_CrosshairPanel:OnTrackPointInteraction(InteractionID, Params)
  _SP.Logger.Log("c_UMG_Scenario_Date_CrosshairPanel:OnTrackPointInteraction InteractionID: %s", tostring(InteractionID))
  if self.bClosing or self.bTrackPointInteractionLocked or not self:IsWidgetBPValid() then
    _SP.Logger.Log("c_UMG_Scenario_Date_CrosshairPanel:OnTrackPointInteraction skipped, InteractionID: %s", tostring(InteractionID))
    return
  end
  local TrackID = Params and Params.TrackID or nil
  local TrackPointInstance
  local SelectedIndex = tonumber(InteractionID)
  if TrackID then
    TrackPointInstance = self.TrackPointManager and self.TrackPointManager:GetInstanceByTrackID(TrackID) or nil
    if not (TrackPointInstance and TrackPointInstance.WidgetBP) or not TrackPointInstance.WidgetBP:IsValid() then
      _SP.Logger.Log("c_UMG_Scenario_Date_CrosshairPanel:OnTrackPointInteraction stale TrackID: %s, InteractionID: %s", tostring(TrackID), tostring(InteractionID))
      if nil ~= InteractionID and self.TrackIDMap then
        self.TrackIDMap[InteractionID] = nil
      end
      if self.CurFocusTrackID == TrackID then
        self.CurFocusTrackID = nil
        if self.CrosshairController then
          self.CrosshairController:ClearOverlappingTrackPointParams()
        end
      end
      if self.Crosshair then
        self.Crosshair:StopEffect("Hover_In")
      end
      return
    end
  end
  self.bTrackPointInteractionLocked = true
  if TrackPointInstance and TrackPointInstance.TrackPointParam then
    local RandomGroupID = TrackPointInstance.TrackPointParam.RandomGroupID
    if nil ~= RandomGroupID and "" ~= RandomGroupID then
      local RandomItem = self:SelectRandomGroupItem(RandomGroupID)
      if RandomItem then
        SelectedIndex = tonumber(RandomItem.SelectedIndex)
        _SP.Logger.Log("c_UMG_Scenario_Date_CrosshairPanel:OnTrackPointInteraction random node selected, " .. "ScenarioInstanceID: %s, TrackID: %s, RandomGroupID: %s, " .. "NodeID: %s, SelectedIndex: %s", tostring(self.ScenarioInstanceID), tostring(TrackID), tostring(RandomGroupID), tostring(RandomItem.NodeID), tostring(SelectedIndex))
      end
    end
  end
  if TrackID and TrackPointInstance and TrackPointInstance.Controller then
    _SP.AudioUtil.PlayAudioAt2DSync(250597)
    if self.CurFocusTrackID == TrackID then
      if TrackPointInstance.Controller and TrackPointInstance.Controller.SetGamepadHovered then
        TrackPointInstance.Controller:SetGamepadHovered(false)
      end
      self.CurFocusTrackID = nil
      if self.CrosshairController then
        self.CrosshairController:ClearOverlappingTrackPointParams()
      end
      if self.Crosshair then
        self.Crosshair:StopEffect("Hover_In")
      end
    end
    if 2 == self.CurInputDevice and TrackPointInstance.Controller and TrackPointInstance.Controller.PlayGamepadPressed then
      TrackPointInstance.Controller:PlayGamepadPressed()
    end
    self.TrackPointManager:RemoveByTrackID(TrackID)
    if nil ~= InteractionID and self.TrackIDMap then
      self.TrackIDMap[InteractionID] = nil
    end
  end
  if self.ScenarioPlayer and self.OnPlayerChooseCallback then
    self.OnPlayerChooseCallback(self.ScenarioPlayer, SelectedIndex)
  else
    _SP.Logger.LogError("c_UMG_Scenario_Date_CrosshairPanel:OnTrackPointInteraction ScenarioPlayer or OnPlayerChooseCallback is nil")
  end
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.ScenarioUISys then
    self.ScenarioUISys:NotifyCrosshairVisible(false)
  end
  self:RefreshScenarioDialogueBindKeyState()
end

function c_UMG_Scenario_Date_CrosshairPanel:OnInputDeviceChanged(InputDeviceType)
  if self.CurFocusTrackID and (2 ~= InputDeviceType or self.bPOVUIHiddenByFOV) then
    local FocusInstance = self.TrackPointManager and self.TrackPointManager:GetInstanceByTrackID(self.CurFocusTrackID) or nil
    if FocusInstance and FocusInstance.Controller and FocusInstance.Controller.SetGamepadHovered then
      FocusInstance.Controller:SetGamepadHovered(false)
    end
    self.CurFocusTrackID = nil
    self.bIsGamepadCrosshairSnapped = false
    if self.CrosshairController then
      self.CrosshairController:ClearOverlappingTrackPointParams()
    end
    if self.Crosshair then
      self.Crosshair:StopEffect("Hover_In")
    end
  end
  self.CurInputDevice = InputDeviceType
  if self.bPOVUIHiddenByFOV then
    if self.ScenarioUISys then
      self.ScenarioUISys:NotifyCrosshairVisible(false)
    end
    self:HideCrosshair()
    return
  end
  if 2 == InputDeviceType then
    if self.ScenarioUISys then
      self.ScenarioUISys:NotifyCrosshairVisible(true)
    end
    self:ShowCrosshair()
  else
    self.bIsGamepadCrosshairSnapped = false
    if self.ScenarioUISys then
      self.ScenarioUISys:NotifyCrosshairVisible(false)
    end
    self:HideCrosshair()
  end
end

function c_UMG_Scenario_Date_CrosshairPanel:GetMaxSize()
  local ViewportSize = UE.UWidgetLayoutLibrary.GetViewportSize(_SP.GetWorld()) / UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  return ViewportSize.X, ViewportSize.Y
end

function c_UMG_Scenario_Date_CrosshairPanel:ShowTrackPointByTrackID(TrackID)
  if not self.TrackPointManager then
    return
  end
  local Instance = self.TrackPointManager:GetInstanceByTrackID(TrackID)
  if Instance and Instance.WidgetBP then
    Instance.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Scenario_Date_CrosshairPanel:HideTrackPointByTrackID(TrackID)
  if not self.TrackPointManager then
    return
  end
  local Instance = self.TrackPointManager:GetInstanceByTrackID(TrackID)
  if Instance and Instance.WidgetBP then
    Instance.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_Date_CrosshairPanel:ShowTrackPanel()
  if self.TrackPanel and self.TrackPanel:GetTrackBox() then
    self.TrackPanel:GetTrackBox():SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Scenario_Date_CrosshairPanel:HideTrackPanel()
  if self.TrackPanel and self.TrackPanel:GetTrackBox() then
    self.TrackPanel:GetTrackBox():SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_Date_CrosshairPanel:ShowCrosshair()
  if self.Crosshair then
    self.Crosshair:Show()
    if self.ScenarioUISys then
      self.ScenarioUISys:NotifyCrosshairVisible(true)
    end
  end
end

function c_UMG_Scenario_Date_CrosshairPanel:HideCrosshair()
  if self.Crosshair then
    self.Crosshair:Hide()
    if self.ScenarioUISys then
      self.ScenarioUISys:NotifyCrosshairVisible(false)
    end
  end
end

function c_UMG_Scenario_Date_CrosshairPanel:ShowAll()
  self:ShowTrackPanel()
  self:ShowCrosshair()
end

function c_UMG_Scenario_Date_CrosshairPanel:HideAll()
  self:HideTrackPanel()
  self:HideCrosshair()
end

function c_UMG_Scenario_Date_CrosshairPanel:SetPOVUIHiddenByFOV(bHidden)
  bHidden = true == bHidden
  if self.bPOVUIHiddenByFOV == bHidden then
    return
  end
  self.bPOVUIHiddenByFOV = bHidden
  _SP.Logger.Log("c_UMG_Scenario_Date_CrosshairPanel:SetPOVUIHiddenByFOV bHidden: %s", tostring(bHidden))
  if bHidden then
    if self.ScenarioUISys then
      self.ScenarioUISys:NotifyCrosshairVisible(false)
    end
    self:HideAll()
    return
  end
  self:ShowTrackPanel()
  self:OnInputDeviceChanged(self.CurInputDevice or _SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_Scenario_Date_CrosshairPanel:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_Date_CrosshairPanel:CloseScenarioWidget")
  self.bClosing = true
  self.PendingInteraction = nil
  self:RefreshScenarioDialogueBindKeyState()
  local ScenarioUISys = self.ParentSubModule and self.ParentSubModule.SubSystems and self.ParentSubModule.SubSystems.ScenarioUISys
  if ScenarioUISys then
    ScenarioUISys:UnRegisterCrosshairPanel(self)
  end
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  if self.OnInteractionHandle and self.CrosshairController then
    self.CrosshairController:UnRegisterOnInteractionTriggered(self.OnInteractionHandle)
    self.OnInteractionHandle = nil
  end
  if self.TrackPointManager then
    self.TrackPointManager:OnDestruct()
    self.TrackPointManager = nil
  end
  if self.Crosshair then
    self.Crosshair:OnDestruct()
    self.Crosshair = nil
  end
  self.CrosshairController = nil
  if self.TrackPanel then
    self.TrackPanel:OnDestruct()
    self.TrackPanel = nil
  end
  self.TrackIDMap = {}
  self.CurFocusTrackID = nil
  self.PendingInteraction = nil
  self.bTrackPointInteractionLocked = false
  self.DesiredCrosshairPosition = nil
  self.SnapDistance = nil
  self.OptionRecord = nil
  self.ScenarioPlayer = nil
  self.OnPlayerChooseCallback = nil
  self.ScenarioInstanceID = nil
  self.POVInfo = nil
  self.bPOVUIHiddenByFOV = false
  self.bIsGamepadCrosshairSnapped = false
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:StopAllAnimations()
    local CommonOut = self.WidgetBP.Common_Out
    if CommonOut then
      local AnimEndTime = CommonOut:GetEndTime()
      self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.AnimCommonOutPlayEnd, {})
      self.WidgetBP:PlayAnimation(CommonOut)
    else
      _SP.Logger.LogWarn("c_UMG_Scenario_Date_CrosshairPanel:CloseScenarioWidget Common_Out not found")
      self:AnimCommonOutPlayEnd()
    end
  end
end

function c_UMG_Scenario_Date_CrosshairPanel:AnimCommonOutPlayEnd()
  _SP.Logger.Log("c_UMG_Scenario_Date_CrosshairPanel:AnimCommonOutPlayEnd")
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

return c_UMG_Scenario_Date_CrosshairPanel
