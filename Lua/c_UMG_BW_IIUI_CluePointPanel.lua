local c_UMG_BW_IIUI_CluePointPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local CluePointPoolInitCount = 5

function c_UMG_BW_IIUI_CluePointPanel:OnInitialize()
  self.BaseDelegateID = 1
  self.PoolInfoMap = {}
  self.ViewModel:OpenWidget(self.WidgetName)
  local BPPath = self.ParentSubModule.SubModuleConfig.CluePointBPPath
  self.CluePointPoolHandle = _SP.UIManager:CreateUIPool(BPPath, CluePointPoolInitCount, self.ParentSubModule, nil, self, self.OnCluePointPoolCreated)
  if not self.CluePointPoolHandle then
    _SP.Logger.LogError("c_UMG_BW_IIUI_CluePointPanel:OnInitialize CreateUIPool CluePoint failed")
  end
  self.OnFastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function c_UMG_BW_IIUI_CluePointPanel:OnUnInitialize()
  if self.OnFastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnFastCoreTickHandle)
    self.OnFastCoreTickHandle = nil
  end
  self:ClearAllCluePoint()
  if self.CluePointPoolHandle then
    _SP.UIManager:DestroyUIPool(self.CluePointPoolHandle)
    self.CluePointPoolHandle = nil
  end
end

function c_UMG_BW_IIUI_CluePointPanel:AddCluePointToPanel(ClueList, ParentController, bNeedTick)
  local EntryControllerMap = {}
  for _, Clue in pairs(ClueList) do
    local CluePoint_Lua = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_InspectItemUI/Controller/EntryController/lt_BW_IIUI_EntryController_CluePoint").New(Clue, ParentController)
    local ClueID = Clue.ID
    EntryControllerMap[ClueID] = CluePoint_Lua
  end
  local DelegateID = self.BaseDelegateID
  self.BaseDelegateID = self.BaseDelegateID + 1
  self.PoolInfoMap[DelegateID] = {CluePointMap = EntryControllerMap, bNeedTick = bNeedTick}
  self:TryAttachCluePoints()
  return DelegateID, EntryControllerMap
end

function c_UMG_BW_IIUI_CluePointPanel:OnCluePointPoolCreated(UIPoolHandle)
  if not UIPoolHandle then
    _SP.Logger.LogError("c_UMG_BW_IIUI_CluePointPanel:OnCluePointPoolCreated UIPoolHandle is nil")
    return
  end
  self.CluePointPoolHandle = UIPoolHandle
  self:TryAttachCluePoints()
end

function c_UMG_BW_IIUI_CluePointPanel:OnCluePointPoolExpansion(handleID)
  self:TryAttachCluePoints()
end

function c_UMG_BW_IIUI_CluePointPanel:TryAttachCluePoints()
  local pool = self.CluePointPoolHandle
  if not pool or not pool:IsCreateFinishedAndIdle() then
    return
  end
  if not self.WidgetBP or not self.WidgetBP.TrackBox then
    return
  end
  for _, PoolInfo in pairs(self.PoolInfoMap) do
    for _, EntryController in pairs(PoolInfo.CluePointMap) do
      if EntryController.PoolWidget == nil then
        local Widget = pool:Pick(self.ParentSubModule, self)
        if not Widget then
          local NeedCount = 0
          for _, Info in pairs(self.PoolInfoMap) do
            for _, EC in pairs(Info.CluePointMap) do
              if EC.PoolWidget == nil then
                NeedCount = NeedCount + 1
              end
            end
          end
          _SP.UIManager:ExpandUIPoolAsync(pool, NeedCount, self, self.OnCluePointPoolExpansion)
          return
        end
        EntryController.PoolWidget = Widget
        self:AddWidgetToPanel(Widget, EntryController)
      end
    end
  end
end

function c_UMG_BW_IIUI_CluePointPanel:AddWidgetToPanel(Widget, EntryController)
  if self.WidgetBP.TrackBox and Widget and EntryController then
    local Clue = EntryController.Clue
    local Pivot = UE.FVector2D(0.5, 0.5)
    local WorldLocation = _SP.TypeConversion.toUEVector(Clue.ClueLocation) or UE.FVector(0, 0, 0)
    local PixelOffset = UE.FVector2D(0, 0)
    local ZOrder = 0
    local bHoldOnBorder = false
    local bShowInView = true
    local TrackID = self.WidgetBP.TrackBox:AddTrackByWidget(Widget, WorldLocation, Pivot, PixelOffset, ZOrder, bHoldOnBorder, bShowInView)
    EntryController:SetWidgetBP(Widget.CluePoint, TrackID)
  end
end

function c_UMG_BW_IIUI_CluePointPanel:RemoveCluePointByDelegateID(DelegateID, bNoClearHandle)
  local PoolInfo = self.PoolInfoMap[DelegateID]
  if not PoolInfo then
    return
  end
  for _, EntryController in pairs(PoolInfo.CluePointMap) do
    if EntryController.TrackID then
      self.WidgetBP.TrackBox:RemoveById(EntryController.TrackID)
    end
    if EntryController.PoolWidget and self.CluePointPoolHandle then
      self.CluePointPoolHandle:Push(EntryController.PoolWidget)
      EntryController.PoolWidget = nil
    end
    EntryController:OnDestruct()
  end
  if not bNoClearHandle then
    self.PoolInfoMap[DelegateID] = nil
  end
end

function c_UMG_BW_IIUI_CluePointPanel:ClearAllCluePoint()
  for DelegateID, _ in pairs(self.PoolInfoMap) do
    self:RemoveCluePointByDelegateID(DelegateID, true)
  end
  self.PoolInfoMap = {}
end

function c_UMG_BW_IIUI_CluePointPanel:HideCluePointByDelegateID(DelegateID)
  local PoolInfo = self.PoolInfoMap[DelegateID]
  if not PoolInfo then
    return
  end
  for _, EntryController in pairs(PoolInfo.CluePointMap) do
    EntryController:Hide()
  end
end

function c_UMG_BW_IIUI_CluePointPanel:OnFastCoreTick(DeltaTime)
  for _, PoolInfo in pairs(self.PoolInfoMap) do
    local CluePointMap = PoolInfo.CluePointMap
    for _, EntryController in pairs(CluePointMap) do
      local TrackID = EntryController.TrackID
      if TrackID and EntryController.WidgetBP and PoolInfo.bNeedTick then
        local WorldLocation = _SP.TypeConversion.toUEVector(EntryController.Clue.ClueLocation) or UE.FVector(0, 0, 0)
        self.WidgetBP.TrackBox:UpdateWorldById(TrackID, WorldLocation)
      end
      EntryController:SetIsInViewport(self.WidgetBP.TrackBox:IsTrackVisibleById_CPP(TrackID))
      EntryController:OnCoreTick(DeltaTime)
    end
  end
end

return c_UMG_BW_IIUI_CluePointPanel
