SMODS.Joker{
    key = "mirrorjoker",
    loc_txt = {
        name = "Mirror Joker",
        text = {
            "Copies ability of",
            "the opposite {C:attention}Joker{}",
            "in your lineup"
        },
        unlock = {
            "Unlocked by default."
        }
    },
    pos = { x = 0, y = 0 },
    display_size = { w = 71, h = 95 },
    cost = 5,
    rarity = 3,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = "jokers",
    pools = { ["modprefix_mycustom_jokers"] = true },

    loc_vars = function(self, info_queue, card)
        if card.area and card.area == G.jokers then
            local mirror_target
            for i = 1, #G.jokers.cards do
                if G.jokers.cards[i] == card then
                    local opposite_index = #G.jokers.cards - i + 1
                    mirror_target = G.jokers.cards[opposite_index]
                    break
                end
            end
            local compatible = mirror_target and mirror_target ~= card and mirror_target.config.center.blueprint_compat
            main_end = {
                {
                    n = G.UIT.C,
                    config = { align = "bm", minh = 0.4 },
                    nodes = {
                        {
                            n = G.UIT.C,
                            config = {
                                ref_table = card,
                                align = "m",
                                colour = compatible and mix_colours(G.C.GREEN, G.C.JOKER_GREY, 0.8)
                                    or mix_colours(G.C.RED, G.C.JOKER_GREY, 0.8),
                                r = 0.05,
                                padding = 0.06,
                            },
                            nodes = {
                                {
                                    n = G.UIT.T,
                                    config = {
                                        text = " "
                                            .. localize("k_" .. (compatible and "compatible" or "incompatible"))
                                            .. " ",
                                        colour = G.C.UI.TEXT_LIGHT,
                                        scale = 0.32 * 0.8,
                                    },
                                },
                            },
                        },
                    },
                },
            }
        end
        return { main_end = main_end }
    end,

    calculate = function(self, card, context)
        local mirror_target = nil
        for i = 1, #G.jokers.cards do
            if G.jokers.cards[i] == card then
                local opposite_index = #G.jokers.cards - i + 1
                mirror_target = G.jokers.cards[opposite_index]
                break
            end
        end
        if mirror_target and mirror_target ~= card then
            return SMODS.blueprint_effect(card, mirror_target, context)
        end
    end,
}

SMODS.Joker{ -- Rigoletto
    key = "rigoletto",
    config = {
        extra = {
            xmultvar = 1,
            CardsSold = 0,
            respect = 0
        }
    },

    loc_txt = {
        name = "Rigoletto",
        text = {
            "Turns a random {C:attention}Joker{}",
            "{C:spectral}Negative{} every 10 cards sold."
        },
        unlock = { "" }
    },

    pos = { x = 1, y = 0 },
    display_size = { w = 71, h = 95 },
    cost = 20,
    rarity = 4,
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = true,
    unlocked = true,
    discovered = true,
    atlas = "jokers",
    soul_pos = { x = 2, y = 0 },
    in_pool = function(self, args)
        return (
            not args 
            or args.source ~= 'sho' and args.source ~= 'buf' and args.source ~= 'jud' 
            or args.source == 'rif' or args.source == 'rta' or args.source == 'sou' or args.source == 'uta' or args.source == 'wra'
        ) and true
    end,

    loc_vars = function(self, info_queue, card)
        local sold_count = card.ability.extra.CardsSold or 0
        local remaining = 10 - sold_count
        
        local text = "[" .. remaining .. "]"
        
        local main_end = {
            {
                n = G.UIT.T,
                config = {
                    colour = G.C.UI.TEXT_INACTIVE,
                    text = text,
                    scale = 0.32
                }
            }
        }

        return { main_end = main_end }
    end,

    calculate = function(self, card, context)
        if not context.selling_card then
            card.ability.extra.sell_ran = false
        end

        if context.selling_card and not card.ability.extra.sell_ran then
            card.ability.extra.sell_ran = true
            card.ability.extra.CardsSold = (card.ability.extra.CardsSold or 0) + 1

            if card.ability.extra.CardsSold >= 10 then
                card.ability.extra.CardsSold = 0
                card.ability.extra.respect = (card.ability.extra.respect or 0) + 1

                local available_jokers = {}
                for _, joker in ipairs(G.jokers.cards) do
                    if joker ~= card and not (joker.edition and joker.edition.negative) then
                        table.insert(available_jokers, joker)
                    end
                end

                if #available_jokers > 0 then
                    local target_joker = pseudorandom_element(available_jokers, pseudoseed("neg_joker"))
                    if target_joker then
                        G.E_MANAGER:add_event(Event({
                            func = function()
                                target_joker:set_edition("e_negative", true)
                                return true
                            end
                        }))
                    end
                end
            end
        end

        if (card.ability.extra.respect or 0) > 0 and not context.blueprint_card then
            card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {
                message = "Negative",
                colour = G.C.GREEN
            })
            card.ability.extra.respect = (card.ability.extra.respect or 0) - 1
        end

        return {}
    end
}