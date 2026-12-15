local c_UMG_GFP_SuspensionPrompt_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GFP_SuspensionPrompt_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_Other_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_GFP_SuspensionPrompt_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GFP_SuspensionPrompt_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GFP_SuspensionPrompt_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GFP_SuspensionPrompt_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GFP_SuspensionPrompt_Base:OnShow Please override this function on Controller")
end

function c_UMG_GFP_SuspensionPrompt_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GFP_SuspensionPrompt_Base:OnHidden Please override this function on Controller")
end

function c_UMG_GFP_SuspensionPrompt_Base:BindEvent_Button_Other_OnClicked()
  _SP.Logger.LogWarn("c_UMG_GFP_SuspensionPrompt_Base:BindEvent_Button_Other_OnClicked Please override this function on Controller")
end

return c_UMG_GFP_SuspensionPrompt_Base
