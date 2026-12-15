local Support = {}

function Support.Copy(value, seen, includeField)
  if type(value) ~= "table" then
    return value
  end
  seen = seen or {}
  if nil ~= seen[value] then
    return seen[value]
  end
  local result = {}
  seen[value] = result
  for key, child in pairs(value) do
    if nil == includeField or includeField(value, key) then
      result[Support.Copy(key, seen, includeField)] = Support.Copy(child, seen, includeField)
    end
  end
  return result
end

function Support.CopyTable(value)
  return _SP.DeepCopyTable(value or {}, {})
end

function Support.FrameworkCopy(value)
  if _SP ~= nil and type(_SP.DeepCopyTable) == "function" then
    return _SP.DeepCopyTable(value, {})
  end
  return Support.Copy(value)
end

function Support.FrameworkCopyValue(value)
  if type(value) ~= "table" then
    return value
  end
  return Support.FrameworkCopy(value)
end

function Support.FrameworkCopyValues(value)
  if _SP ~= nil and type(_SP.DeepCopyTable) == "function" then
    return _SP.DeepCopyTable(value, {})
  end
  if type(value) ~= "table" then
    return value
  end
  local result = {}
  for key, child in pairs(value) do
    result[key] = Support.FrameworkCopyValues(child)
  end
  return result
end

function Support.Result(accepted, code, message)
  return {
    Accepted = accepted,
    Code = code,
    Message = message
  }
end

function Support.Read(container, first, second, index)
  if type(container) ~= "table" then
    return nil
  end
  local value = container[first]
  if nil == value then
    value = container[second]
  end
  if nil == value and nil ~= index then
    value = container[index]
  end
  return value
end

function Support.ReadTable(container, upper, lower)
  if type(container) ~= "table" then
    return {}
  end
  local value = container[upper] or container[lower]
  return type(value) == "table" and value or {}
end

function Support.IsWidgetValid(widget)
  return nil ~= widget and (type(widget.IsValid) ~= "function" or widget:IsValid())
end

function Support.GetInputEditor(widget)
  if nil == widget then
    return nil
  end
  if nil ~= UE and nil ~= UE.UMultiLineEditableTextBox and type(widget.IsA) == "function" then
    if widget:IsA(UE.UMultiLineEditableTextBox) then
      return widget
    end
    if nil ~= UE.USizeBox and widget:IsA(UE.USizeBox) then
      local content = widget:GetContent()
      if nil ~= content and content:IsA(UE.UMultiLineEditableTextBox) then
        return content
      end
    end
  end
  return widget.EditableText_Para
end

function Support.GuardedCall(callback, ...)
  return pcall(callback, ...)
end

return Support
