local c_UMG_Scenario_SceneWidget_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Scenario_SceneWidget_Base:OnInitialize()
  _SP.Logger.LogWarn("c_UMG_Scenario_SceneWidget_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Scenario_SceneWidget_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Scenario_SceneWidget_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Scenario_SceneWidget_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Scenario_SceneWidget_Base:OnShow Please override this function on Controller")
end

function c_UMG_Scenario_SceneWidget_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Scenario_SceneWidget_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Scenario_SceneWidget_Base
