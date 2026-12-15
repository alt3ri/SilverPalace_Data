local lt_UILoader = {}
local NextHandleID = 0
local ENABLE_INPUT_ECLOSEINPUTEVENTTYPES = {
  [_SP.UIManager.UIManagerConfig.ECloseInputEventType.Close] = true,
  [_SP.UIManager.UIManagerConfig.ECloseInputEventType.Block] = true
}
local UIAssetLoadingType = {
  UserWidget_Dynamic = 1,
  UserWidget_Static = 2,
  ViewModel_Static = 3
}

function lt_UILoader:OnConstruct()
  _SP.Logger.LogWithGFrameNumber("[lt_UILoader:OnConstruct] init start")
  self.LoadAssetHandleTbl = {}
  self.HandleCallBackTbl = {}
  self.CallBackDelegateTbl = {}
  self.bIsInBoardCastLoadingFinish = false
  self.bViewModelCreated = false
  self.NeedBoardCastLoadingID = {}
  self.NeedBoardCastLoadingID[UIAssetLoadingType.ViewModel_Static] = {}
  self.NeedBoardCastLoadingID[UIAssetLoadingType.UserWidget_Dynamic] = {}
  self.NeedBoardCastLoadingID[UIAssetLoadingType.UserWidget_Static] = {}
  self.NeedBoardCastLoadingID_Pending = {}
  self.NeedBoardCastLoadingID_Pending[UIAssetLoadingType.ViewModel_Static] = {}
  self.NeedBoardCastLoadingID_Pending[UIAssetLoadingType.UserWidget_Dynamic] = {}
  self.NeedBoardCastLoadingID_Pending[UIAssetLoadingType.UserWidget_Static] = {}
  self.LoadingViewModelTbl = {}
  self.LoadingWidgetTbl_Dynamic = {}
  self.LoadingWidgetTbl_Static = {}
  self.ViewModelInfoMap = {}
  self.ControllerInfoMap = {}
  self.WidgetCreationGroups = {}
  self.CreatedControllerIDMap = {}
  self.CreateViewModelIDMap = {}
  self.DynamicControllerInfoMap = {}
  local Budget = _SP.UIManager.UIManagerConfig.WidgetPreparationBudget or {}
  _SP.UIManager.UIManager:ConfigureWidgetPreparationBudget(Budget.PC or 2.0, Budget.Mobile or 1.0)
  self.Handle_WidgetClassReady = _SP.DelegateEntry:RegisterCPPDelegate_WidgetClassReady(_SP.UIManager.UIManager.OnUserWidgetClassReady, self, self.OnPreparedUserWidgetClass)
  self.Handle_WidgetClassFailed = _SP.DelegateEntry:RegisterCPPDelegate_WidgetClassFailed(_SP.UIManager.UIManager.OnUserWidgetClassPreparationFailed, self, self.OnPreparedUserWidgetClassFailed)
  self.Handle_WidgetCreationFailed = _SP.DelegateEntry:RegisterCPPDelegate_WidgetClassFailed(_SP.UIManager.UIManager.OnUserWidgetCreationFailed, self, self.OnUserWidgetCreationFailed)
  self.Handle_ViewModelWidgetCreated = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnViewModelWidgetCreated, self, self.CPPCallBack_OnUserWidgetCreated)
  _SP.Logger.LogWithGFrameNumber("[lt_UILoader]OnConstruct init done")
end

function lt_UILoader:PrepareDumpAllStayAsset()
end

function lt_UILoader:DumpAllStayAsset()
end

function lt_UILoader:OnLevelStateChanged(SwitchToTargetModuleType, ArriveState, WaitingList)
end

function lt_UILoader:OnUnInitialize()
  local PendingCreationIDs = {}
  for ControllerID, Group in pairs(self.WidgetCreationGroups) do
    Group.CallBackDelegate:UnBind()
    Group.FailureDelegate:UnBind()
    if not Group.bFinished then
      PendingCreationIDs[#PendingCreationIDs + 1] = ControllerID
    end
  end
  for _, ControllerID in ipairs(PendingCreationIDs) do
    self:DestroyCreatedUserWidget(ControllerID)
  end
  self.WidgetCreationGroups = {}
  for HandleID in pairs(self.LoadingWidgetTbl_Static) do
    _SP.UIManager.UIManager:CancelLoadedUserWidgetPreparation(HandleID)
  end
  for HandleID in pairs(self.LoadingWidgetTbl_Dynamic) do
    _SP.UIManager.UIManager:CancelLoadedUserWidgetPreparation(HandleID)
  end
  if self.Handle_WidgetClassReady then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.Handle_WidgetClassReady)
    self.Handle_WidgetClassReady = nil
  end
  if self.Handle_WidgetClassFailed then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.Handle_WidgetClassFailed)
    self.Handle_WidgetClassFailed = nil
  end
  if self.Handle_WidgetCreationFailed then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.Handle_WidgetCreationFailed)
    self.Handle_WidgetCreationFailed = nil
  end
  if nil ~= self.Handle_ViewModelWidgetCreated then
    _SP.CppEventCenter:UnRegisterCppEvent(self.Handle_ViewModelWidgetCreated)
    self.Handle_ViewModelWidgetCreated = nil
  end
  self.CPPViewModel = nil
  self.bViewModelCreated = false
end

function lt_UILoader:LoadAsset(InID, Path, Tag, LuaObject, CallBack, ...)
  _SP.UIManager:UILog("[lt_UILoader]LoadAsset InID=%s Path=%s Tag=%s", tostring(InID), tostring(Path), tostring(Tag))
  local LoadHandleInfo = self.LoadAssetHandleTbl[Path]
  local RetHandleID = InID
  local BindDelegate = _SP.DeclarationUtil.LuaDelegate()
  BindDelegate:Bind(LuaObject, CallBack, ...)
  if nil == LoadHandleInfo then
    local AssetLoadingID = _SP.LoadManager:AsyncLoadAsset(Path, self, self.OnLoadAssetFinish, {Path}, Tag)
    self.LoadAssetHandleTbl[Path] = {
      LoadHandleID = AssetLoadingID,
      bHaveLoaded = false,
      LoadedAsset = nil
    }
    self.HandleCallBackTbl[AssetLoadingID] = {
      [RetHandleID] = {
        LoadingHandleID = RetHandleID,
        AssetLoadingID = AssetLoadingID,
        bHaveExecute = false,
        Path = Path
      }
    }
    self.CallBackDelegateTbl[RetHandleID] = {
      BindDelegate = BindDelegate,
      Path = Path,
      LoadHandleID = AssetLoadingID
    }
    _SP.UIManager:UILog("[lt_UILoader]LoadAsset start async load AssetLoadingID=%s RetHandleID=%s", tostring(AssetLoadingID), tostring(RetHandleID))
  else
    local AssetLoadingID = LoadHandleInfo.LoadHandleID
    self.CallBackDelegateTbl[RetHandleID] = {
      BindDelegate = BindDelegate,
      Path = Path,
      LoadHandleID = LoadHandleInfo.LoadHandleID
    }
    if nil == self.HandleCallBackTbl[AssetLoadingID] then
      self.HandleCallBackTbl[AssetLoadingID] = {}
      _SP.Logger.LogWarn("[lt_UILoader]LoadAsset HandleCallBackTbl[AssetLoadingID] was nil, reinit. AssetLoadingID=%s", tostring(AssetLoadingID))
    end
    self.HandleCallBackTbl[AssetLoadingID][RetHandleID] = {
      LoadingHandleID = RetHandleID,
      AssetLoadingID = AssetLoadingID,
      bHaveExecute = false,
      Path = Path
    }
    _SP.UIManager:UILog("[lt_UILoader]LoadAsset reuse load handle AssetLoadingID=%s RetHandleID=%s", tostring(AssetLoadingID), tostring(RetHandleID))
    if self.LoadAssetHandleTbl[Path].bLoadFinished == true or self.LoadAssetHandleTbl[Path].bHaveLoaded == true then
      if nil ~= self.LoadAssetHandleTbl[Path].LoadedAsset then
        _SP.UIManager:UILog("[lt_UILoader]LoadAsset already loaded, immediate callback RetHandleID=%s", tostring(RetHandleID))
        self:OnLoadAssetFinish(AssetLoadingID, self.LoadAssetHandleTbl[Path].LoadedAsset, Path)
      else
        self:OnLoadAssetFinish(AssetLoadingID, nil, Path, self.LoadAssetHandleTbl[Path].ErrorCode)
      end
    end
  end
  return RetHandleID
end

function lt_UILoader:CheckAssetLoaded(AssetPath)
  local exists = self.LoadAssetHandleTbl[AssetPath] ~= nil
  local loaded = exists and self.LoadAssetHandleTbl[AssetPath].bHaveLoaded or false
  _SP.UIManager:UILog("[lt_UILoader]CheckAssetLoaded Path=%s exists=%s loaded=%s", tostring(AssetPath), tostring(exists), tostring(loaded))
  if self.LoadAssetHandleTbl[AssetPath] == nil then
    return false
  end
  return self.LoadAssetHandleTbl[AssetPath].bHaveLoaded
end

function lt_UILoader:GetLoadedAsset(AssetPath)
  local info = self.LoadAssetHandleTbl[AssetPath]
  _SP.UIManager:UILog("[lt_UILoader]GetLoadedAsset Path=%s exists=%s", tostring(AssetPath), tostring(nil ~= info))
  if nil == info then
    _SP.Logger.LogWarn("[lt_UILoader]GetLoadedAsset Path=%s info==nil", tostring(AssetPath))
    return nil
  end
  return info.LoadedAsset
end

function lt_UILoader:GetLoadedAsset_ByLoadingID(LoadingID)
  local cb = self.CallBackDelegateTbl[LoadingID]
  _SP.UIManager:UILog("[lt_UILoader]GetLoadedAsset_ByLoadingID LoadingID=%s hasCB=%s", tostring(LoadingID), tostring(nil ~= cb))
  if nil == cb then
    _SP.Logger.LogWarn("[lt_UILoader]GetLoadedAsset_ByLoadingID LoadingID=%s hasCB==nil", tostring(LoadingID))
    return nil
  end
  return self:GetLoadedAsset(cb.Path)
end

function lt_UILoader:OnCoreTick(DeltaTime)
  if self.bIsInBoardCastLoadingFinish then
    return
  end
  for LoadingType, LoadingHandleList in pairs(self.NeedBoardCastLoadingID_Pending) do
    if #LoadingHandleList > 0 then
      for i = 1, #LoadingHandleList do
        table.insert(self.NeedBoardCastLoadingID[LoadingType], LoadingHandleList[i])
      end
      self.NeedBoardCastLoadingID_Pending[LoadingType] = {}
    end
  end
  local BroadcastBatch
  for LoadingType, LoadingHandleList in pairs(self.NeedBoardCastLoadingID) do
    if #LoadingHandleList > 0 then
      local LoadingTable
      if LoadingType == UIAssetLoadingType.ViewModel_Static then
        LoadingTable = self.LoadingViewModelTbl
      elseif LoadingType == UIAssetLoadingType.UserWidget_Dynamic then
        LoadingTable = self.LoadingWidgetTbl_Dynamic
      elseif LoadingType == UIAssetLoadingType.UserWidget_Static then
        LoadingTable = self.LoadingWidgetTbl_Static
      end
      local Candidates = {}
      for i = 1, #LoadingHandleList do
        local Handle = LoadingHandleList[i]
        Candidates[i] = {
          Handle = Handle,
          Info = LoadingTable and LoadingTable[Handle]
        }
      end
      BroadcastBatch = BroadcastBatch or {}
      BroadcastBatch[#BroadcastBatch + 1] = {LoadingType = LoadingType, Candidates = Candidates}
      self.NeedBoardCastLoadingID[LoadingType] = {}
    end
  end
  if not BroadcastBatch then
    return
  end
  self.bIsInBoardCastLoadingFinish = true
  for _, Batch in ipairs(BroadcastBatch) do
    local LoadingType = Batch.LoadingType
    local Candidates = Batch.Candidates
    if LoadingType == UIAssetLoadingType.ViewModel_Static then
      for i = 1, #Candidates do
        local Handle = Candidates[i].Handle
        local Info = self.LoadingViewModelTbl[Handle]
        _SP.UIManager:UILog("[lt_UILoader]OnCoreTick VM_Static broadcast Handle=%s", tostring(Handle))
        if Info and Info == Candidates[i].Info then
          Info.SubModule:OnViewModelLoadFinish(Handle)
        end
      end
    elseif LoadingType == UIAssetLoadingType.UserWidget_Dynamic then
      for i = 1, #Candidates do
        local Handle = Candidates[i].Handle
        _SP.UIManager:UILog("[lt_UILoader]OnCoreTick UW_Dynamic broadcast Handle=%s", tostring(Handle))
        local DynamicLoadingInfo = self.LoadingWidgetTbl_Dynamic[Handle]
        if nil ~= DynamicLoadingInfo and DynamicLoadingInfo == Candidates[i].Info and not DynamicLoadingInfo.Group.bFailed and not DynamicLoadingInfo.Group.bCancelled and not DynamicLoadingInfo.Group.bFinished then
          DynamicLoadingInfo.Group.bFinished = true
          local LoadedAssetList = {}
          for j = 1, #DynamicLoadingInfo.WidgetInfoTbl do
            LoadedAssetList[j] = self:GetLoadedAsset(DynamicLoadingInfo.WidgetInfoTbl[j].WidgetPath)
          end
          DynamicLoadingInfo.CallBackDelegate:Execute(Handle, LoadedAssetList)
        else
          _SP.Logger.LogWarn("[lt_UILoader]OnCoreTick UW_Dynamic broadcast Handle=%s DynamicLoadingInfo==nil", tostring(Handle))
        end
      end
    elseif LoadingType == UIAssetLoadingType.UserWidget_Static then
      for i = 1, #Candidates do
        local Handle = Candidates[i].Handle
        _SP.UIManager:UILog("[lt_UILoader]OnCoreTick UW_Static broadcast Handle=%s", tostring(Handle))
        local DynamicLoadingInfo = self.LoadingWidgetTbl_Static[Handle]
        if nil ~= DynamicLoadingInfo and DynamicLoadingInfo == Candidates[i].Info and not DynamicLoadingInfo.Group.bFailed and not DynamicLoadingInfo.Group.bCancelled and not DynamicLoadingInfo.Group.bFinished then
          DynamicLoadingInfo.Group.bFinished = true
          local LoadedAssetList = {}
          for j = 1, #DynamicLoadingInfo.WidgetInfoTbl do
            LoadedAssetList[j] = self:GetLoadedAsset(DynamicLoadingInfo.WidgetInfoTbl[j].WidgetPath)
          end
          DynamicLoadingInfo.SubModule:OnViewModelLoadFinish()
        else
          _SP.Logger.LogWarn("[lt_UILoader]OnCoreTick UW_Static broadcast Handle=%s DynamicLoadingInfo==nil", tostring(Handle))
        end
      end
    else
      _SP.Logger.LogWarn("[lt_UILoader]OnCoreTick Unknown LoadingType=%s", tostring(LoadingType))
    end
  end
  self.bIsInBoardCastLoadingFinish = false
end

function lt_UILoader:MakeHandleID()
  NextHandleID = NextHandleID + 1
  _SP.UIManager:UILog("[lt_UILoader]MakeHandleID NewID=%s", tostring(NextHandleID))
  return NextHandleID
end

function lt_UILoader:RemoveFromBroadcastQueue(HandleID)
  for _, list in pairs(self.NeedBoardCastLoadingID) do
    for i = #list, 1, -1 do
      if list[i] == HandleID then
        table.remove(list, i)
        _SP.UIManager:UILog("[lt_UILoader] Removed released handle from BroadcastQueue: %s", tostring(HandleID))
      end
    end
  end
  for _, list in pairs(self.NeedBoardCastLoadingID_Pending) do
    for i = #list, 1, -1 do
      if list[i] == HandleID then
        table.remove(list, i)
        _SP.UIManager:UILog("[lt_UILoader] Removed released handle from PendingQueue: %s", tostring(HandleID))
      end
    end
  end
end

function lt_UILoader:ReleaseLoadedAsset_FromSubModule(AssetLoadHandle)
  if self.CallBackDelegateTbl[AssetLoadHandle] ~= nil or nil ~= self.LoadingViewModelTbl[AssetLoadHandle] then
    self:ReleaseLoadedAsset(AssetLoadHandle)
  end
end

function lt_UILoader:ReleaseLoadedAsset(AssetLoadHandle)
  _SP.UIManager.UIManager:CancelLoadedUserWidgetPreparation(AssetLoadHandle)
  _SP.UIManager:UILog("[lt_UILoader]ReleaseLoadedAsset AssetLoadHandle=%s", tostring(AssetLoadHandle))
  local Info = self.CallBackDelegateTbl[AssetLoadHandle]
  if nil == Info then
    if nil ~= self.LoadingViewModelTbl[AssetLoadHandle] then
      self.LoadingViewModelTbl[AssetLoadHandle] = nil
      self.CreateViewModelIDMap[AssetLoadHandle] = nil
      self:RemoveFromBroadcastQueue(AssetLoadHandle)
    else
      _SP.Logger.LogWarn("[lt_UILoader]ReleaseLoadedAsset: AssetLoadHandle not exist or already released. ID=%s", tostring(AssetLoadHandle))
    end
    return
  end
  local LoadHandleID = Info.LoadHandleID
  local Path = Info.Path
  local BindDelegate = Info.BindDelegate
  local bRealRelease = false
  if nil ~= self.LoadingWidgetTbl_Dynamic[AssetLoadHandle] then
    if self.LoadingWidgetTbl_Dynamic[AssetLoadHandle].HandleIDList then
      _SP.RemoveValue(self.LoadingWidgetTbl_Dynamic[AssetLoadHandle].HandleIDList, AssetLoadHandle)
    end
    self.LoadingWidgetTbl_Dynamic[AssetLoadHandle] = nil
  elseif nil ~= self.LoadingWidgetTbl_Static[AssetLoadHandle] then
    if self.LoadingWidgetTbl_Static[AssetLoadHandle].HandleIDList then
      _SP.RemoveValue(self.LoadingWidgetTbl_Static[AssetLoadHandle].HandleIDList, AssetLoadHandle)
    end
    self.LoadingWidgetTbl_Static[AssetLoadHandle] = nil
  elseif nil ~= self.LoadingViewModelTbl[AssetLoadHandle] then
    self.LoadingViewModelTbl[AssetLoadHandle] = nil
  else
    _SP.Logger.LogWarn("[lt_UILoader]ReleaseLoadedAsset: Found in DelegateTbl but not in any LoadingTbl. ID=%s", tostring(AssetLoadHandle))
  end
  self:RemoveFromBroadcastQueue(AssetLoadHandle)
  if nil ~= self.HandleCallBackTbl[LoadHandleID] then
    if nil ~= self.HandleCallBackTbl[LoadHandleID][AssetLoadHandle] then
      self.HandleCallBackTbl[LoadHandleID][AssetLoadHandle] = nil
      if BindDelegate then
        BindDelegate:UnBind()
      end
      local left = _SP.CountOfTableValue(self.HandleCallBackTbl[LoadHandleID])
      if left <= 0 then
        self.HandleCallBackTbl[LoadHandleID] = nil
        bRealRelease = true
      end
    else
      _SP.Logger.LogWarn("[lt_UILoader]ReleaseLoadedAsset: Handle logic mismatch (Delegate exists but not in CallBackTbl). ID=%s", tostring(AssetLoadHandle))
    end
  end
  if true == bRealRelease then
    self.LoadAssetHandleTbl[Path] = nil
    _SP.LoadManager:ReleaseLoadHandle(LoadHandleID)
    _SP.UIManager:UILog("[lt_UILoader]ReleaseLoadedAsset: REAL UNLOAD performed. LoadHandleID=%s Path=%s", tostring(LoadHandleID), tostring(Path))
  end
  self.CallBackDelegateTbl[AssetLoadHandle] = nil
end

function lt_UILoader:OnLoadAssetFinish(DelegateID, Asset, Path, ErrorCode)
  local AssetInfo = self.LoadAssetHandleTbl[Path]
  if nil == AssetInfo then
    return
  end
  local CallBackTbl = self.HandleCallBackTbl[AssetInfo.LoadHandleID]
  if nil == CallBackTbl then
    return
  end
  local bSucceeded = nil ~= Asset and (nil == ErrorCode or ErrorCode == _SP.LoadManager.LoadError.Success)
  AssetInfo.bLoadFinished = true
  AssetInfo.bHaveLoaded = bSucceeded
  AssetInfo.LoadedAsset = bSucceeded and Asset or nil
  AssetInfo.ErrorCode = ErrorCode
  local Pending = {}
  for HandleID, Info in pairs(CallBackTbl) do
    if not Info.bHaveExecute then
      Pending[#Pending + 1] = {HandleID = HandleID, Info = Info}
    end
  end
  for _, Candidate in ipairs(Pending) do
    local HandleID = Candidate.HandleID
    local Current = self.HandleCallBackTbl[AssetInfo.LoadHandleID]
    local DelegateInfo = self.CallBackDelegateTbl[HandleID]
    if Current and Current[HandleID] == Candidate.Info and not Candidate.Info.bHaveExecute and DelegateInfo then
      Candidate.Info.bHaveExecute = true
      if not bSucceeded and (self.LoadingWidgetTbl_Static[HandleID] or self.LoadingWidgetTbl_Dynamic[HandleID]) then
        self:OnPreparedUserWidgetClassFailed(nil, HandleID, "Asset load failed: " .. tostring(Path) .. " (" .. tostring(ErrorCode) .. ")")
      else
        DelegateInfo.BindDelegate:Execute(HandleID, AssetInfo.LoadedAsset)
      end
    end
  end
end

function lt_UILoader:LoadViewModel_Static(GameSubModuleBase_UI, ViewModelName, Tag)
  local HandleID = self:MakeHandleID()
  _SP.UIManager:UILog("[lt_UILoader:LoadViewModel_Static] HandleID=%s ViewModelName=%s Tag=%s", tostring(HandleID), tostring(ViewModelName), tostring(Tag))
  self.LoadingViewModelTbl[HandleID] = {ViewModelName = ViewModelName, SubModule = GameSubModuleBase_UI}
  return HandleID
end

function lt_UILoader:OnViewModelLoadFinish_Static(HandleID, ViewModelClass)
  _SP.UIManager:UILog("[lt_UILoader:OnViewModelLoadFinish_Static] HandleID=%s VMClass=%s", tostring(HandleID), tostring(ViewModelClass))
  self:OnAssetLoadOver(UIAssetLoadingType.ViewModel_Static, HandleID)
end

function lt_UILoader:LoadUserWidget_Static(GameSubModuleBase_UI, WidgetInfoTbl, Tag)
  local RetHandleTbl = {}
  local Group = {
    FailureDelegate = _SP.DeclarationUtil.LuaDelegate()
  }
  for i = 1, #WidgetInfoTbl do
    local HandleID = self:MakeHandleID()
    RetHandleTbl[i] = HandleID
    self.LoadingWidgetTbl_Static[HandleID] = {
      WidgetInfo = WidgetInfoTbl[i],
      SubModule = GameSubModuleBase_UI,
      WidgetInfoTbl = WidgetInfoTbl,
      WidgetIndex = i,
      HandleIDList = RetHandleTbl,
      Group = Group,
      bLoaded = false
    }
  end
  for i = 1, #RetHandleTbl do
    self:LoadAsset(RetHandleTbl[i], WidgetInfoTbl[i].WidgetPath, Tag, self, self.OnUserWidgetLoadFinish_Static)
  end
  return RetHandleTbl
end

function lt_UILoader:OnUserWidgetLoadFinish_Static(HandleID, UserWidgetClass)
  local Info = self.LoadingWidgetTbl_Static[HandleID]
  if Info and not Info.Group.bFailed then
    _SP.UIManager.UIManager:PrepareLoadedUserWidget(UserWidgetClass, HandleID)
  end
end

function lt_UILoader:LoadUserWidget_Dynamic(GameSubModuleBase_UI, WidgetInfoTbl, Tag, LuaObject, CallBack, ...)
  if nil == WidgetInfoTbl then
    _SP.Logger.LogWarn("lt_UILoader:LoadUserWidget_Dynamic() WidgetInfoTbl is nil")
    return {}
  end
  _SP.UIManager:UILog("[lt_UILoader:LoadUserWidget_Dynamic] count=%d Tag=%s", #WidgetInfoTbl, tostring(Tag))
  local RetHandleTbl = {}
  local Group = {
    FailureDelegate = _SP.DeclarationUtil.LuaDelegate()
  }
  local CallBackDelegate = _SP.DeclarationUtil.LuaDelegate()
  CallBackDelegate:Bind(LuaObject, CallBack, ...)
  for i = 1, #WidgetInfoTbl do
    local HandleID = self:MakeHandleID()
    table.insert(RetHandleTbl, HandleID)
    self.LoadingWidgetTbl_Dynamic[HandleID] = {
      WidgetInfo = WidgetInfoTbl[i],
      SubModule = GameSubModuleBase_UI,
      WidgetInfoTbl = WidgetInfoTbl,
      WidgetIndex = i,
      CallBackDelegate = CallBackDelegate,
      HandleIDList = RetHandleTbl,
      Group = Group,
      bLoaded = false
    }
  end
  for i = 1, #RetHandleTbl do
    local HandleID = RetHandleTbl[i]
    if nil ~= GameSubModuleBase_UI.MarkLoadUserWidgetFromUILoader_Dynamic then
      GameSubModuleBase_UI:MarkLoadUserWidgetFromUILoader_Dynamic(HandleID, WidgetInfoTbl[i].WidgetPath)
    end
    _SP.UIManager:UILog("[lt_UILoader:LoadUserWidget_Dynamic] enqueue i=%d HandleID=%s Path=%s", i, tostring(HandleID), tostring(WidgetInfoTbl[i].WidgetPath))
    self:LoadAsset(HandleID, WidgetInfoTbl[i].WidgetPath, Tag, self, self.OnUserWidgetLoadFinish_Dynamic, ...)
  end
  return RetHandleTbl
end

function lt_UILoader:OnUserWidgetLoadFinish_Dynamic(HandleID, UserWidgetClass)
  local Info = self.LoadingWidgetTbl_Dynamic[HandleID]
  if Info and not Info.Group.bFailed then
    _SP.UIManager.UIManager:PrepareLoadedUserWidget(UserWidgetClass, HandleID)
  end
end

function lt_UILoader:OnPreparedUserWidgetClass(DelegateID, HandleID, UserWidgetClass)
  if nil == HandleID or nil == UserWidgetClass then
    _SP.Logger.LogError("[lt_UILoader] Invalid widget readiness payload: handle=%s class=%s", tostring(HandleID), tostring(UserWidgetClass))
    return
  end
  local Dynamic = self.LoadingWidgetTbl_Dynamic[HandleID]
  local Info = Dynamic or self.LoadingWidgetTbl_Static[HandleID]
  if not Info or Info.Group.bFailed or Info.Group.bFinished then
    return
  end
  Info.bLoaded = true
  if Dynamic then
    Info.ControllerClass = _SP.DeclarationUtil.SubModuleController(Info.WidgetInfo.LuaFile or _SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
  end
  local Loading = Dynamic and self.LoadingWidgetTbl_Dynamic or self.LoadingWidgetTbl_Static
  for _, Id in ipairs(Info.HandleIDList) do
    local Member = Loading[Id]
    if not Member or not Member.bLoaded then
      return
    end
  end
  if not Info.Group.bQueued then
    Info.Group.bQueued = true
    self:OnAssetLoadOver(Dynamic and UIAssetLoadingType.UserWidget_Dynamic or UIAssetLoadingType.UserWidget_Static, HandleID)
  end
end

function lt_UILoader:BindUserWidgetLoadFailed(HandleID, LuaObject, CallBack, ...)
  local Info = self.LoadingWidgetTbl_Dynamic[HandleID] or self.LoadingWidgetTbl_Static[HandleID]
  if not Info then
    return
  end
  Info.Group.FailureDelegate:Bind(LuaObject, CallBack, ...)
  Info.Group.bFailureBound = true
  if Info.Group.bFailed and not Info.Group.bFailureDelivered then
    Info.Group.bFailureDelivered = true
    Info.Group.FailureDelegate:ExecuteIfBind(HandleID, Info.Group.FailureReason)
  end
end

function lt_UILoader:OnPreparedUserWidgetClassFailed(DelegateID, HandleID, Reason)
  if nil == HandleID then
    _SP.Logger.LogError("[lt_UILoader] Invalid widget failure payload: %s", tostring(Reason))
    return
  end
  local Info = self.LoadingWidgetTbl_Dynamic[HandleID] or self.LoadingWidgetTbl_Static[HandleID]
  if not Info or Info.Group.bFailed or Info.Group.bFinished then
    return
  end
  Info.Group.bFailed = true
  Info.Group.FailureReason = Reason
  for _, Id in ipairs(Info.HandleIDList) do
    _SP.UIManager.UIManager:CancelLoadedUserWidgetPreparation(Id)
    self:RemoveFromBroadcastQueue(Id)
  end
  _SP.Logger.LogError("[lt_UILoader] UserWidget preparation failed: %s", tostring(Reason))
  Info.Group.bFailureDelivered = true == Info.Group.bFailureBound
  Info.Group.FailureDelegate:ExecuteIfBind(HandleID, Reason)
  if Info.SubModule and Info.SubModule.OnUserWidgetLoadFailed then
    Info.SubModule:OnUserWidgetLoadFailed(HandleID, Reason)
  end
end

function lt_UILoader:OnAssetLoadOver(AssetType, HandleID)
  _SP.UIManager:UILog("[lt_UILoader]OnAssetLoadOver AssetType=%s HandleID=%s inBroadcast=%s", tostring(AssetType), tostring(HandleID), tostring(self.bIsInBoardCastLoadingFinish))
  if self.bIsInBoardCastLoadingFinish == false then
    table.insert(self.NeedBoardCastLoadingID[AssetType], HandleID)
    _SP.UIManager:UILog("[lt_UILoader]OnAssetLoadOver queued. queueLen=%d", #self.NeedBoardCastLoadingID[AssetType])
  else
    table.insert(self.NeedBoardCastLoadingID_Pending[AssetType], HandleID)
    _SP.UIManager:UILog("[lt_UILoader]OnAssetLoadOver bIsInBoardCastLoadingFinish==true")
  end
end

function lt_UILoader:CreateViewModel(LoadingHandleID, SubModule)
  _SP.UIManager:UILog("[lt_UILoader]CreateViewModel LoadingHandleID=%s", tostring(LoadingHandleID))
  local RetID = self:MakeHandleID()
  local LoadingInfo = self.LoadingViewModelTbl[LoadingHandleID]
  if nil == LoadingInfo then
    _SP.Logger.LogWarn("[lt_UILoader]CreateViewModel LoadingInfo nil LoadingHandleID=%s", tostring(LoadingHandleID))
    return RetID
  end
  if not self.bViewModelCreated then
    _SP.UIManager.UIManager:StartCreateTargetViewModelWithNoAsset()
    local CPPViewModel = _SP.UIManager.UIManager:GetViewModel()
    if CPPViewModel then
      self:RegisterCPPViewModel(CPPViewModel)
      self.bViewModelCreated = true
    else
      _SP.Logger.LogWarn("[lt_UILoader]CreateViewModel StartCreateTargetViewModel CPPViewModel nil")
      return RetID
    end
  end
  _SP.UIManager:UILog("[lt_UILoader]CreateViewModel StartCreateTargetViewModel RetID=%s ViewModelName=%s", tostring(RetID), tostring(LoadingInfo.ViewModelName))
  self.CreateViewModelIDMap[LoadingHandleID] = RetID
  self.ViewModelInfoMap[RetID] = {
    SubModule = SubModule,
    ViewModel = nil,
    ViewModelID = RetID,
    bCreated = false,
    LoadingHandleID = LoadingHandleID
  }
  self:CreateViewModel_Lua(RetID)
  return RetID
end

function lt_UILoader:GetCPPViewModel()
  return self.CPPViewModel
end

function lt_UILoader:CreateViewModel_Lua(ViewModelID)
  local ViewModelInfo = self.ViewModelInfoMap[ViewModelID]
  if nil == ViewModelInfo then
    _SP.Logger.LogWarn("[lt_UILoader]CreateViewModel_Lua ViewModelInfo nil ViewModelID=%s", tostring(ViewModelID))
    return
  end
  local ViewModelLuaPath = _SP.CommonDefine.LuaFilePath.ViewModelLuaPath
  local ViewModelLuaClass = _SP.MakeClass(ViewModelLuaPath)
  local ViewModel_LuaObj = ViewModelLuaClass.New()
  ViewModel_LuaObj.ViewModelID = ViewModelID
  ViewModel_LuaObj:OnInitialize()
  self:RegisterViewModel(ViewModelID, ViewModel_LuaObj)
  self.ViewModelInfoMap[ViewModelID].bCreated = true
  if nil == self.ViewModelInfoMap[ViewModelID].ViewModel then
    _SP.Logger.LogWarn("[lt_UILoader:CreateViewModel_Lua][call bowen.shi] ViewModel is nil ViewModelID=%s", tostring(ViewModelID))
  end
  if self.CPPViewModel then
    self.CPPViewModel:RegisterLuaViewModel(ViewModelID, ViewModel_LuaObj)
  end
  _SP.UIManager:UILog("[lt_UILoader]CreateViewModel_Lua ViewModelID=%s", tostring(ViewModelID))
  ViewModelInfo.SubModule:OnViewModelCreatedFinish(ViewModelID)
end

function lt_UILoader:RegisterViewModel(ViewModelID, ViewModel)
  _SP.UIManager:UILog("[lt_UILoader]RegisterViewModel ViewModelID=%s ViewModel=%s", tostring(ViewModelID), tostring(ViewModel))
  if self.ViewModelInfoMap[ViewModelID] == nil then
    _SP.Logger.LogWarn("[lt_UILoader]RegisterViewModel ViewModelID not exist ViewModelID=%s", tostring(ViewModelID))
    return
  end
  self.ViewModelInfoMap[ViewModelID].ViewModel = ViewModel
end

function lt_UILoader:RegisterCPPViewModel(ViewModel)
  self.CPPViewModel = ViewModel
end

function lt_UILoader:GetViewModel(ViewModelID)
  if self.ViewModelInfoMap[ViewModelID] == nil then
    return
  end
  return self.ViewModelInfoMap[ViewModelID].ViewModel
end

function lt_UILoader:CreateUserWidget_Dynamic(LoadingHandleList, bAutoInitialize, SubModule, ViewModelID, LuaObject, CallBack, ...)
  _SP.UIManager:UILog("[lt_UILoader]CreateUserWidget_Dynamic count=%d ViewModelID=%s", #LoadingHandleList, tostring(ViewModelID))
  local RetHandleList = {}
  local CallBackDelegate = _SP.DeclarationUtil.LuaDelegate()
  CallBackDelegate:Bind(LuaObject, CallBack, ...)
  local Group = {
    ControllerIDs = RetHandleList,
    CallBackDelegate = CallBackDelegate,
    FailureDelegate = _SP.DeclarationUtil.LuaDelegate(),
    Owner = setmetatable({SubModule}, {__mode = "v"})
  }
  local LoadedAssets = {}
  local MissingAssetID
  for i = 1, #LoadingHandleList do
    local LoadedAsset = self:GetLoadedAsset_ByLoadingID(LoadingHandleList[i])
    local RetHandleID = self:MakeHandleID()
    RetHandleList[#RetHandleList + 1] = RetHandleID
    self.WidgetCreationGroups[RetHandleID] = Group
    LoadedAssets[i] = LoadedAsset
    if nil == LoadedAsset and not MissingAssetID then
      MissingAssetID = RetHandleID
    end
    self.ControllerInfoMap[RetHandleID] = {
      SubModule = SubModule,
      LoadingHandleID = LoadingHandleList[i],
      UserWidgetID = RetHandleID,
      bCreated = false,
      ControllerLoadIDGroupList = RetHandleList,
      CallBackDelegate = CallBackDelegate,
      ViewModelID = ViewModelID,
      bIsDynamicController = true,
      bAutoInitialize = bAutoInitialize
    }
    if self.CPPViewModel then
      self.CPPViewModel:RegisterControllerIDToViewModelID(RetHandleID, ViewModelID)
    end
  end
  if MissingAssetID then
    self:OnUserWidgetCreationFailed(nil, MissingAssetID, "Loaded UserWidget class is unavailable")
  else
    for i, RetHandleID in ipairs(RetHandleList) do
      if Group.bFailed or Group.bCancelled then
        break
      end
      _SP.UIManager.UIManager:StartCreateTargetUserWidget(LoadedAssets[i], RetHandleID)
    end
  end
  return RetHandleList
end

function lt_UILoader:BindUserWidgetCreationFailed(ControllerID, LuaObject, CallBack, ...)
  local Group = self.WidgetCreationGroups[ControllerID]
  if not Group or Group.bCancelled or Group.bFinished or Group.bFailureDelivered then
    return
  end
  Group.FailureDelegate:Bind(LuaObject, CallBack, ...)
  Group.bFailureBound = Group.FailureDelegate:IsBinded()
  self:DeliverUserWidgetCreationFailure(Group)
end

function lt_UILoader:DeliverUserWidgetCreationFailure(Group)
  if not (Group.bFailed and Group.bFailureBound) or Group.bFailureDelivered then
    return
  end
  Group.bFailureDelivered = true
  Group.FailureDelegate:ExecuteIfBind(Group.FailedControllerID, Group.FailureReason)
  Group.FailureDelegate:UnBind()
end

function lt_UILoader:OnUserWidgetCreationFailed(DelegateID, ControllerID, Reason)
  local Group = self.WidgetCreationGroups[ControllerID]
  if not Group or Group.bFailed or Group.bCancelled or Group.bFinished then
    return
  end
  Group.bFailed = true
  Group.FailedControllerID = ControllerID
  Group.FailureReason = Reason
  Group.CallBackDelegate:UnBind()
  for _, ID in ipairs(Group.ControllerIDs) do
    self:DestroyCreatedUserWidget(ID, true)
  end
  _SP.Logger.LogError("[lt_UILoader] UserWidget creation failed: id=%s reason=%s", tostring(ControllerID), tostring(Reason))
  self:DeliverUserWidgetCreationFailure(Group)
end

function lt_UILoader:CPPCallBack_OnUserWidgetCreated(ControllerID)
  local Group = self.WidgetCreationGroups[ControllerID]
  if not Group or Group.bFailed or Group.bCancelled or Group.bFinished or Group.bCompleting then
    return
  end
  _SP.UIManager:UILog("[lt_UILoader]CPPCallBack_OnUserWidgetCreated ControllerID=%s", tostring(ControllerID))
  if self.ControllerInfoMap[ControllerID] == nil then
    _SP.Logger.LogWarn("[lt_UILoader]CPPCallBack_OnUserWidgetCreated ControllerID not exist ControllerID=%s", tostring(ControllerID))
    return
  end
  self.ControllerInfoMap[ControllerID].bCreated = true
  local TargetID = -1
  local CallbackTbl = {}
  for i = 1, #self.ControllerInfoMap[ControllerID].ControllerLoadIDGroupList do
    TargetID = self.ControllerInfoMap[ControllerID].ControllerLoadIDGroupList[i]
    if self.ControllerInfoMap[TargetID] == nil then
      _SP.Logger.LogWarn("[lt_UILoader][call bowen.shi] ControllerInfoMap[TargetID] nil ControllerID=%s TargetID=%s", tostring(ControllerID), tostring(TargetID))
      return
    end
    if self.ControllerInfoMap[TargetID].bCreated == false then
      _SP.UIManager:UILog("[lt_UILoader]CPPCallBack_OnUserWidgetCreated waiting TargetID=%s", tostring(TargetID))
      return
    end
    CallbackTbl[#CallbackTbl + 1] = TargetID
  end
  Group.bCompleting = true
  local bInitialized, FailureReason = self:InitializeControllerList(ControllerID)
  if Group.bFailed or Group.bCancelled or not self.ControllerInfoMap[ControllerID] then
    return
  end
  if not bInitialized then
    self:OnUserWidgetCreationFailed(nil, ControllerID, FailureReason or "Controller initialization did not complete")
    return
  end
  Group.bFinished = true
  Group.FailureDelegate:UnBind()
  Group.CallBackDelegate:Execute(CallbackTbl)
  Group.CallBackDelegate:UnBind()
  _SP.UIManager:UILog("[lt_UILoader]CPPCallBack_OnUserWidgetCreated all done ControllerID=%s", tostring(ControllerID))
end

function lt_UILoader:InitializeControllerList(ExecuteFromController)
  _SP.UIManager:UILog("[lt_UILoader]InitializeControllerList from ControllerID=%s", tostring(ExecuteFromController))
  local Group = self.WidgetCreationGroups[ExecuteFromController]
  local ExecuteInfo = self.ControllerInfoMap[ExecuteFromController]
  if not (Group and ExecuteInfo) or Group.bCancelled or Group.bFailed then
    return false
  end
  local InitializationPlan = {}
  for i = 1, #Group.ControllerIDs do
    local ID = Group.ControllerIDs[i]
    local Info = self.ControllerInfoMap[ID]
    if not Info then
      return false, "Controller creation record missing: " .. tostring(ID)
    end
    local LoadingInfo = Info.LoadingHandleID and self.LoadingWidgetTbl_Dynamic[Info.LoadingHandleID]
    if not LoadingInfo or not LoadingInfo.WidgetInfo then
      return false, "Controller loading metadata missing: " .. tostring(ID)
    end
    if not LoadingInfo.ControllerClass or type(LoadingInfo.ControllerClass.New) ~= "function" then
      return false, "Controller class missing: " .. tostring(LoadingInfo.WidgetInfo.LuaFile)
    end
    InitializationPlan[i] = {Info = Info, LoadingInfo = LoadingInfo}
  end
  local PreparedViewModel = self:GetViewModel(ExecuteInfo.ViewModelID)
  if not PreparedViewModel then
    return false, "Controller ViewModel missing: " .. tostring(ExecuteInfo.ViewModelID)
  end
  if not ExecuteInfo.SubModule then
    return false, "Controller ParentSubModule missing"
  end
  local LoadingHandleID = -1
  local WidgetInfo = {}
  local TargetID = -1
  local ViewModel
  local ViewModelID = -1
  local CreatedControllerList = {}
  for i = 1, #Group.ControllerIDs do
    TargetID = Group.ControllerIDs[i]
    if Group.bCancelled or Group.bFailed or self.ControllerInfoMap[TargetID] ~= InitializationPlan[i].Info then
      return false
    end
    local LoadingInfo = InitializationPlan[i].LoadingInfo
    if self.LoadingWidgetTbl_Dynamic[InitializationPlan[i].Info.LoadingHandleID] ~= LoadingInfo then
      return false, "Controller loading metadata released during initialization: " .. tostring(TargetID)
    end
    ViewModelID = ExecuteInfo.ViewModelID
    _SP.UIManager.UIManager:RegisterWidgetToViewModel(TargetID)
    if Group.bCancelled or Group.bFailed or self.ControllerInfoMap[TargetID] ~= InitializationPlan[i].Info then
      return false
    end
    LoadingHandleID = InitializationPlan[i].Info.LoadingHandleID
    WidgetInfo = LoadingInfo.WidgetInfo
    if WidgetInfo.WindowLayer == nil then
      _SP.Logger.LogWarn("[lt_UILoader]InitializeControllerList WidgetInfo.WindowLayer nil WidgetPath=%s", tostring(WidgetInfo.WidgetPath))
    end
    local WindowLayer = WidgetInfo.WindowLayer or _SP.CommonDefine.UIWindowLayer.LayerDefault
    if WindowLayer > 0 then
      _SP.UIManager:UILog("[lt_UILoader]InitializeControllerList AddWidgetToLayer WidgetPath=%s", tostring(WidgetInfo.WidgetPath))
      _SP.UIManager.UIManager:AddWidgetToLayer(WindowLayer, TargetID, WidgetInfo.ZOrder)
    elseif WindowLayer < 0 then
      _SP.Logger.LogError("[lt_UILoader]InitializeControllerList WidgetInfo.WindowLayer invalid WidgetPath=%s, WindowLayer=%s", tostring(WidgetInfo.WidgetPath), tostring(WindowLayer))
    else
      _SP.UIManager:UILog("[lt_UILoader]InitializeControllerList WidgetInfo.WindowLayer == 0 WidgetPath=%s", tostring(WidgetInfo.WidgetPath))
    end
    if Group.bCancelled or Group.bFailed or not self.ControllerInfoMap[TargetID] then
      return false
    end
    if _SP.UIManager.UIManager.InitViewModelWidgetLuaBinding then
      _SP.UIManager.UIManager:InitViewModelWidgetLuaBinding(TargetID)
    end
    if Group.bCancelled or Group.bFailed or not self.ControllerInfoMap[TargetID] then
      return false
    end
    _SP.UIManager:UILog("[lt_UILoader]InitializeControllerList ControllerID=%s WidgetPath=%s Z=%s Layer=%s", tostring(TargetID), tostring(WidgetInfo.WidgetPath), tostring(WidgetInfo.ZOrder), tostring(WindowLayer))
    local ControllerClass = LoadingInfo.ControllerClass
    if nil ~= ControllerClass then
      local NewController = ControllerClass.New()
      if Group.bCancelled or Group.bFailed or not self.ControllerInfoMap[TargetID] then
        return false
      end
      if not NewController then
        return false, "Controller constructor returned nil: " .. tostring(WidgetInfo.LuaFile)
      end
      ViewModel = self:GetViewModel(ViewModelID)
      if nil == ViewModel then
        _SP.Logger.LogWarn("[lt_UILoader][call bowen.shi] ViewModel nil ViewModelID=%s", tostring(ViewModelID))
        return false, "Controller ViewModel disappeared: " .. tostring(ViewModelID)
      end
      CreatedControllerList[#CreatedControllerList + 1] = NewController
      NewController.ParentSubModule = ExecuteInfo.SubModule
      if nil == NewController.ParentSubModule then
        _SP.Logger.LogWarn("[lt_UILoader][call bowen.shi] ParentSubModule nil Path=%s", tostring(self.LoadingWidgetTbl_Dynamic[LoadingHandleID].WidgetInfo.LuaFile))
        return false, "Controller ParentSubModule disappeared"
      end
      NewController.bIsDynamicController = ExecuteInfo.bIsDynamicController
      NewController.bAutoInitialize = ExecuteInfo.bAutoInitialize
      NewController.ParentSystem = NewController.ParentSubModule:GetSubModuleSystem(WidgetInfo.SystemName)
      NewController.WidgetInfo = WidgetInfo
      NewController.ViewModelID = ViewModelID
      NewController.ControllerID = TargetID
      NewController.SystemFunctionType = WidgetInfo.SystemFunctionType
      NewController.WidgetName = WidgetInfo.WidgetName
      NewController.bShowHomeButton = WidgetInfo.bShowHomeButton ~= false and _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.BigWorld
      if nil ~= NewController.OnConstruct_ControllerBase then
        NewController:OnConstruct_ControllerBase()
      end
      if Group.bCancelled or Group.bFailed or not self.ControllerInfoMap[TargetID] then
        return false
      end
      if self.CPPViewModel then
        self.CPPViewModel:RegisterControllerIDToViewModelID(TargetID, ViewModelID)
      end
      ViewModel:RegisterWidget(TargetID, WidgetInfo.WidgetName, NewController, WidgetInfo.WidgetPath)
      if Group.bCancelled or Group.bFailed or not self.ControllerInfoMap[TargetID] then
        return false
      end
      _SP.UIManager:OnWidgetCreated(NewController.WidgetBP, TargetID, ViewModelID, WindowLayer, WidgetInfo.bExclusiveInput)
      if Group.bCancelled or Group.bFailed or not self.ControllerInfoMap[TargetID] then
        return false
      end
      _SP.UIManager:RegisterUIInputBindingList(TargetID, WidgetInfo.InputBindingList, ENABLE_INPUT_ECLOSEINPUTEVENTTYPES[WidgetInfo.CloseInputEventType] == true)
      _SP.UIManager:UILog("[lt_UILoader:InitializeControllerList] Registered WidgetName=%s ControllerID=%s", tostring(WidgetInfo.WidgetName), tostring(TargetID))
      ViewModel:FindSubController(TargetID)
    else
      _SP.Logger.LogWarn("[lt_UILoader][call bowen.shi] ControllerClass nil Path=%s", tostring(self.LoadingWidgetTbl_Dynamic[LoadingHandleID].WidgetInfo.LuaFile))
      return false, "Controller class disappeared: " .. tostring(WidgetInfo.LuaFile)
    end
  end
  for i = 1, #CreatedControllerList do
    if Group.bCancelled or Group.bFailed then
      return false
    end
    if CreatedControllerList[i].bAutoInitialize == true and nil ~= CreatedControllerList[i].OnInitialize_ControllerBase then
      CreatedControllerList[i]:OnInitialize_ControllerBase()
    end
  end
  return not Group.bCancelled and not Group.bFailed
end

function lt_UILoader:DestroyCreatedUserWidget(ControllerID, bRetainCreationFailure)
  _SP.UIManager:UILog("[lt_UILoader]DestroyCreatedUserWidget ControllerID=%s", tostring(ControllerID))
  local Group = self.WidgetCreationGroups[ControllerID]
  if Group and not Group.bFinished and not Group.bFailed and not Group.bCancelled then
    Group.bCancelled = true
    Group.CallBackDelegate:UnBind()
    Group.FailureDelegate:UnBind()
    for _, ID in ipairs(Group.ControllerIDs) do
      if ID ~= ControllerID then
        self:DestroyCreatedUserWidget(ID)
      end
    end
  end
  if not bRetainCreationFailure then
    self.WidgetCreationGroups[ControllerID] = nil
  end
  local ControllerInfo = self.ControllerInfoMap[ControllerID]
  if nil == ControllerInfo then
    _SP.UIManager:UILog("[lt_UILoader]DestroyCreatedUserWidget ControllerInfo nil ControllerID=%s (maybe destroyed)", tostring(ControllerID))
    return
  end
  if true == ControllerInfo.bDestroying then
    _SP.UIManager:UILog("[lt_UILoader]DestroyCreatedUserWidget already destroying ControllerID=%s", tostring(ControllerID))
    return
  end
  ControllerInfo.bDestroying = true
  if true == ControllerInfo.bCreated then
    local ViewModel = self:GetViewModel(ControllerInfo.ViewModelID)
    if nil ~= ViewModel then
      local Controller = ViewModel:GetWidgetLuaObjectByID(ControllerID)
      if nil ~= Controller then
        Controller:OnUnInitialize_ControllerBase()
      else
        _SP.Logger.LogWarn("[lt_UILoader]DestroyCreatedUserWidget Controller nil ControllerID=%s", tostring(ControllerID))
      end
      ViewModel:UnRegisterWidget(ControllerID)
    end
    _SP.UIManager:UnRegisterUIInputBindingList(ControllerID)
    _SP.UIManager:OnWidgetDestroyed(ControllerID)
    _SP.UIManager:UILog("[lt_UILoader]DestroyCreatedUserWidget Destroyed ControllerID=%s ViewModelID=%s", tostring(ControllerID), tostring(ControllerInfo.ViewModelID))
  else
    _SP.UIManager:UILog("[lt_UILoader]DestroyCreatedUserWidget bCreated==false ControllerID=%s", tostring(ControllerID))
  end
  if self.CPPViewModel then
    self.CPPViewModel:UnRegisterControllerIDToViewModelID(ControllerID)
  end
  if ControllerInfo.bCreated then
    _SP.UIManager.UIManager:UnRegisterWidgetToViewModel(ControllerID)
  end
  _SP.UIManager.UIManager:DestroyTargetUserWidget(ControllerID)
  ControllerInfo.bCreated = false
  self.ControllerInfoMap[ControllerID] = nil
end

function lt_UILoader:DestroyCreatedUserWidgets_FromSubModule(SubModule)
  local ControllerIDList = {}
  local CollectedIDs = {}
  for ControllerID, ControllerInfo in pairs(self.ControllerInfoMap) do
    if ControllerInfo.SubModule == SubModule then
      ControllerIDList[#ControllerIDList + 1] = ControllerID
      CollectedIDs[ControllerID] = true
    end
  end
  for ControllerID, Group in pairs(self.WidgetCreationGroups) do
    if Group.Owner[1] == SubModule and not CollectedIDs[ControllerID] then
      ControllerIDList[#ControllerIDList + 1] = ControllerID
    end
  end
  for _, ControllerID in ipairs(ControllerIDList) do
    self:DestroyCreatedUserWidget(ControllerID)
  end
end

function lt_UILoader:DestroyTargetViewModel(ViewModelID)
  _SP.UIManager:UILog("[lt_UILoader]DestroyTargetViewModel ViewModelID=%s", tostring(ViewModelID))
  local ViewModel = self:GetViewModel(ViewModelID)
  if nil == ViewModel then
    _SP.UIManager:UILog("[lt_UILoader]DestroyTargetViewModel ViewModel nil ViewModelID=%s (maybe destroyed)", tostring(ViewModelID))
    return
  end
  ViewModel:OnUnInitialize()
  if self.CPPViewModel then
    self.CPPViewModel:UnRegisterLuaViewModel(ViewModelID)
  end
  self.ViewModelInfoMap[ViewModelID].bCreated = false
  self.ViewModelInfoMap[ViewModelID] = nil
end

function lt_UILoader:CreateDynamicControllerFromExistingUserWidget(WidgetBP, ParentSubModule, ParentControllerID, DynamicWidgetInfo, EntryWidgetIndex, WidgetNameInWidgetTree)
  local ControllerPath = DynamicWidgetInfo.LuaFile
  local WidgetPath = DynamicWidgetInfo.WidgetPath
  local ControllerName = DynamicWidgetInfo.ControllerName or WidgetNameInWidgetTree
  if nil == ParentSubModule then
    _SP.Logger.LogWarn("[lt_UILoader][call bowen.shi] ParentSubModule nil Path=%s", tostring(ControllerPath))
    return
  end
  local ViewModelID = ParentSubModule.ViewModelID
  local ControllerClass = _SP.DeclarationUtil.SubModuleController(ControllerPath)
  if nil ~= ControllerClass then
    local ViewModel = self:GetViewModel(ViewModelID)
    if nil == ViewModel then
      _SP.Logger.LogWarn("[lt_UILoader][call bowen.shi] ViewModel nil ViewModelID=%s", tostring(ViewModelID))
      return
    end
    local TargetID = self:MakeHandleID()
    local NewController = ControllerClass.New()
    local ParamInfo = {
      ViewModelID = ViewModelID,
      WidgetInfo = DynamicWidgetInfo,
      SubModule = ParentSubModule
    }
    self.DynamicControllerInfoMap[TargetID] = ParamInfo
    local bListController = EntryWidgetIndex and EntryWidgetIndex >= 0 or false
    NewController.WidgetName = ControllerName
    NewController.ParentSubModule = ParentSubModule
    NewController.bIsDynamicController = true
    NewController.bListController = bListController
    NewController.EntryWidgetIndex = EntryWidgetIndex
    NewController.ViewModelID = ViewModelID
    NewController.ControllerID = TargetID
    NewController.ParentControllerID = ParentControllerID
    NewController.WidgetBP = WidgetBP
    if self.CPPViewModel then
      self.CPPViewModel:RegisterControllerIDToViewModelID(TargetID, ViewModelID)
      self.CPPViewModel:RegisterWidgetToViewModel(TargetID, WidgetBP)
      if self.CPPViewModel.InitExtensionWidgetLuaBinding then
        self.CPPViewModel:InitExtensionWidgetLuaBinding(WidgetBP, TargetID)
      end
    end
    ViewModel:RegisterDynamicWidgetController(TargetID, NewController, WidgetPath, ControllerName)
    if nil ~= NewController.OnConstruct_ControllerBase then
      NewController:OnConstruct_ControllerBase()
    end
    _SP.UIManager:OnWidgetCreated(NewController.WidgetBP, TargetID, ViewModelID, 0, false, true)
    _SP.UIManager:RegisterUIInputBindingList(TargetID, DynamicWidgetInfo.InputBindingList, false)
    local ParentController = ViewModel:GetWidgetLuaObjectByID(ParentControllerID)
    if nil ~= ParentController then
      ParentController:RegisterSubController(TargetID)
      _SP.UIManager.UIManager.UserWidgetQueue:AddSubControllerID(ParentControllerID, TargetID)
    end
    return TargetID
  else
    _SP.Logger.LogWarn("[lt_UILoader][call bowen.shi] ControllerClass nil Path=%s", tostring(ControllerPath))
  end
end

function lt_UILoader:DestroyCreatedDynamicController(ControllerID)
  _SP.UIManager:UILog("[lt_UILoader]DestroyCreatedDynamicController ControllerID=%s", tostring(ControllerID))
  if self.DynamicControllerInfoMap[ControllerID] == nil then
    _SP.UIManager:UILog("[lt_UILoader]DestroyCreatedDynamicController ControllerInfo nil ControllerID=%s (maybe destroyed)", tostring(ControllerID))
    return
  end
  local ViewModelID = self.DynamicControllerInfoMap[ControllerID].ViewModelID
  local ViewModel = self:GetViewModel(ViewModelID)
  if nil == ViewModel then
    _SP.UIManager:UILog("[lt_UILoader]DestroyCreatedView ViewModel not found for ControllerID=%s", tostring(ControllerID))
    return
  end
  local DynamicController = ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if nil == DynamicController then
    return
  end
  _SP.UIManager:OnWidgetDestroyed(ControllerID, true)
  _SP.UIManager:UnRegisterUIInputBindingList(ControllerID)
  if nil ~= DynamicController.UnregisterFromParentController then
    DynamicController:UnregisterFromParentController()
  end
  if nil ~= DynamicController.OnUnInitialize_ControllerBase then
    DynamicController:OnUnInitialize_ControllerBase()
  end
  if self.CPPViewModel then
    self.CPPViewModel:UnRegisterControllerIDToViewModelID(ControllerID)
  end
  ViewModel:UnRegisterDynamicWidgetController(ControllerID)
  _SP.UIManager.UIManager:UnRegisterWidgetToViewModel(ControllerID)
  self.DynamicControllerInfoMap[ControllerID] = nil
  _SP.UIManager:UILog("[lt_UILoader]DestroyCreatedDynamicController Destroyed ControllerID=%s ViewModelID=%s", tostring(ControllerID), tostring(ViewModelID))
end

return lt_UILoader
