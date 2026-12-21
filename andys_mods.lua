-- One "Andy's Mods" tab in the game's settings menu (Options → Settings) for all of Andy's mods,
-- instead of a tab each, so the menu's tabs still fit on screen. Each mod adds its settings as a
-- page of the tab, and the buttons at the top of the tab switch between the pages. With only one
-- of the mods installed, the tab is named after its page and has no buttons.
--
-- Each mod has its own copy of this file, and the newest copy is the one used. When changing it,
-- bump VERSION and copy it to the other mods: Andy's Chat, Left Tags, Grouped Sort and Left
-- Vouchers.

do
  local VERSION = 1

  if not (AndysMods and (AndysMods.version or 0) >= VERSION) then
    -- Keeps the page picked last, so the tab opens on it again.
    AndysMods = { version = VERSION, selected = AndysMods and AndysMods.selected }

    local function selected_page(tab)
      for _, page in ipairs(tab.pages) do
        if page.key == AndysMods.selected then return page end
      end
      return tab.pages[1]
    end

    local function page_button(tab, page, chosen)
      return UIBox_button({
        label = { page.label },
        button = "andys_mods_page",
        ref_table = { tab = tab, key = page.key },
        col = true,
        -- Red marks the page showing. Not the game's chosen triangle: it pokes into the tab row.
        colour = chosen and G.C.RED or G.C.BLUE,
        minw = 2.3,
        minh = 0.55,
        scale = 0.4,
        focus_args = { type = "none" },
      })
    end

    local function tab_contents(tab)
      local page = selected_page(tab)
      -- The page is built the way a tab of its own would be. Its root becomes a row under the
      -- buttons; the game lays out its rows the same either way.
      local contents = page.contents()
      contents.n = G.UIT.R

      local rows = {}
      if #tab.pages > 1 then
        local buttons = {}
        for _, other in ipairs(tab.pages) do buttons[#buttons + 1] = page_button(tab, other, other == page) end
        rows[#rows + 1] = { n = G.UIT.R, config = { align = "cm", padding = 0.1 }, nodes = buttons }
      end
      rows[#rows + 1] = contents
      return { n = G.UIT.ROOT, config = { align = "tm", padding = 0, colour = G.C.CLEAR }, nodes = rows }
    end

    -- Shows another page by building the tab again, the way the game's change_tab does, so the
    -- menu resizes to fit it.
    G.FUNCS.andys_mods_page = function(e)
      local ref = e.config.ref_table
      AndysMods.selected = ref.key
      local container = G.OVERLAY_MENU and G.OVERLAY_MENU:get_UIE_by_ID("tab_contents")
      if not container then return end
      container.config.object:remove()
      container.config.object = UIBox({
        definition = tab_contents(ref.tab),
        config = { offset = { x = 0, y = 0 }, parent = container, type = "cm" },
      })
      container.UIBox:recalculate()
    end

    -- Each mod's lovely.toml calls this while the settings menu's tabs are being made.
    -- page = { key, label, contents }, where contents() returns the page like a tab's
    -- tab_definition_function would. A page already added (a second copy of a mod) is skipped.
    function AndysMods.add_page(tabs, page)
      local tab
      for _, existing in ipairs(tabs) do
        if existing.andys_mods then tab = existing end
      end
      if not tab then
        tab = { andys_mods = true, pages = {}, tab_definition_function = tab_contents }
        tab.tab_definition_function_args = tab
        tabs[#tabs + 1] = tab
      end
      for _, existing in ipairs(tab.pages) do
        if existing.key == page.key then return end
      end
      tab.pages[#tab.pages + 1] = page
      table.sort(tab.pages, function(a, b) return a.label < b.label end)
      tab.label = #tab.pages > 1 and "Andy's Mods" or page.label
    end
  end
end
