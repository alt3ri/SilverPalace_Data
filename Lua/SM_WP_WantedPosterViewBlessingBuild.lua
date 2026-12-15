local SM_WP_WantedPosterViewBlessingBuild = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_WP_WantedPosterViewBlessingBuild.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterViewBlessingBuild/SMC_WP_WantedPosterViewBlessingBuild"):New()
SM_WP_WantedPosterViewBlessingBuild.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterViewBlessingBuild/SL_WP_WantedPosterViewBlessingBuild"):New()

function SM_WP_WantedPosterViewBlessingBuild:OnInitialize(MainModuleConfig)
  self.SystemFunctionHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterViewBlessingBuild)
  if self.SystemFunctionHandle then
    self.SystemFunctionHandle:RegisterOnSystemFunctionActive(self, self.OnBlessingBuildHandleActive)
    self.SystemFunctionHandle:RegisterOnSystemFunctionDeActive(self, self.OnBlessingBuildHandleDeActive)
  end
  self.WidgetName = nil
  self.SwitcherHandle = nil
  self.BlessingBuildSystem = self:GetSubModuleSystem("BlessingBuild")
end

function SM_WP_WantedPosterViewBlessingBuild:OnUnInitialize()
  if self.SystemFunctionHandle then
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionActive()
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionDeActive()
  end
  self.SystemFunctionHandle = nil
end

function SM_WP_WantedPosterViewBlessingBuild:OnBlessingBuildHandleActive(Params)
  local SwitcherParams = Params.SwitcherParams
  if SwitcherParams then
    self.WidgetName = SwitcherParams.WidgetName
    self.BlessingBuildSystem:BuildBondBlessingDataList()
    self:OpenWidget(self.WidgetName)
  end
end

function SM_WP_WantedPosterViewBlessingBuild:OnBlessingBuildHandleDeActive(Params)
  if self.WidgetName then
    self:CloseWidget(self.WidgetName)
  end
end

return SM_WP_WantedPosterViewBlessingBuild
