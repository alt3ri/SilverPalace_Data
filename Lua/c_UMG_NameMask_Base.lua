local c_UMG_NameMask_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_NameMask_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_NameMask_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_NameMask_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_NameMask_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_NameMask_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_NameMask_Base:OnShow Please override this function on Controller")
end

function c_UMG_NameMask_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_NameMask_Base:OnHidden Please override this function on Controller")
end

function c_UMG_NameMask_Base:BindEvent_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_NameMask_Base:BindEvent_Btn_Click_OnClicked Please override this function on Controller")
end

return c_UMG_NameMask_Base
