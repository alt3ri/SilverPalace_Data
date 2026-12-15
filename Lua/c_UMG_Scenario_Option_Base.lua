local c_UMG_Scenario_Option_Base = require("Module/ModuleBase/GameSubModuleControllerBase"):New()

function c_UMG_Scenario_Option_Base:OnInitialize()
  _SP.Logger.LogWarn("c_UMG_Scenario_Option_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Scenario_Option_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Scenario_Option_Base:OnShow Please override this function on Controller")
end

function c_UMG_Scenario_Option_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Scenario_Option_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Scenario_Option_Base:OptionButton_OnButtonClicked()
  _SP.Logger.LogWarn("c_UMG_Scenario_Option_Base:OptionButton_OnButtonClicked Please override this function on Controller")
end

return c_UMG_Scenario_Option_Base
