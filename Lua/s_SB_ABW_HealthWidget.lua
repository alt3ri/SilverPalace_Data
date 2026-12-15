local s_SB_ABW_HealthWidget = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_SB_ABW_HealthWidget:OnConstruct(waitingList)
  self.OnCoreTickMultiDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_SB_ABW_HealthWidget:OnInitialize(waitingList)
  self.WeakCurve = nil
  self.WeakHandle = _SP.LoadManager:AsyncLoadAsset(self.SubModuleConfig.WeakCurvePath, self, self.OnWeakCurveLoaded, {}, "AshleyBossHealthWidgetSystem")
end

function s_SB_ABW_HealthWidget:OnInitializeNetworkData(waitingList)
end

function s_SB_ABW_HealthWidget:OnActive()
end

function s_SB_ABW_HealthWidget:OnClear(waitingList)
end

function s_SB_ABW_HealthWidget:OnUnInitialize()
  if self.WeakHandle then
    _SP.LoadManager:ReleaseLoadHandle(self.WeakHandle)
  end
  self.WeakHandle = nil
  self.WeakCurve = nil
end

function s_SB_ABW_HealthWidget:OnWeakCurveLoaded(DelegateID, AssetObject)
  self.WeakCurve = AssetObject
end

function s_SB_ABW_HealthWidget:OnCoreTick(DeltaTime)
  self.OnCoreTickMultiDelegate:Broadcast(DeltaTime)
end

return s_SB_ABW_HealthWidget
