local c_UMG_CharBattleTutorial_Specialty_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharBattleTutorial_Specialty_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CP_Uncompleted_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CP_Complete_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CharBattleTutorial_Specialty_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharBattleTutorial_Specialty_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharBattleTutorial_Specialty_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharBattleTutorial_Specialty_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharBattleTutorial_Specialty_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharBattleTutorial_Specialty_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharBattleTutorial_Specialty_Base:OnHidden Please override this function on Controller")
end

return c_UMG_CharBattleTutorial_Specialty_Base
