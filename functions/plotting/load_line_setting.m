function [color_lines, marker_lines, style_lines] = load_line_setting()
%LOAD_LINE_SETTING Summary of this function goes here
%   INPUT:
%   -> 
%
%	OUTPUT:
%   ->
    
    color_lines = ["#CC0033", "#00629B", "#78BE20", "#772583", "#000000", "#FFCC33"];
    %             ["red", "dark blue", "light green", "dark purple", "light blue", "yellow"]
    marker_lines = ["o", "x", "+", "^", "|", "*"];
    style_lines = ["-", "-.", "--", ":", "--", "-."];
end

