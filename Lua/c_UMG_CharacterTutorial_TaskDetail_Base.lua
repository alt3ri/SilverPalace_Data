local c_UMG_CharacterTutorial_TaskDetail_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterTutorial_TaskDetail_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RichText_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichText_Description_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_CharacterTutorial_TaskDetail_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterTutorial_TaskDetail_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterTutorial_TaskDetail_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterTutorial_TaskDetail_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterTutorial_TaskDetail_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterTutorial_TaskDetail_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterTutorial_TaskDetail_Base:OnHidden Please override this function on Controller")
end

return c_UMG_CharacterTutorial_TaskDetail_Base
