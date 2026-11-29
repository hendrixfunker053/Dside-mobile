
package funkin.backend;

import animate.FlxAnimateAssets;
import animate.AssetType;
import flixel.FlxG;
import openfl.display.BitmapData;

using StringTools;

#if (MODS_ALLOWED || ASSET_REDIRECT)
import sys.FileSystem;
#end

class FlxAnimateAssetBridge
{
    static var installed:Bool = false;

    public static function install():Void
    {
        if (installed) return;
        installed = true;

        FlxAnimateAssets.exists = existsAsset;
        FlxAnimateAssets.getText = getTextAsset;
        FlxAnimateAssets.getBytes = getBytesAsset;
        FlxAnimateAssets.getBitmapData = getBitmapDataAsset;
        FlxAnimateAssets.list = listAssets;
    }

    static function existsAsset(path:String, type:AssetType):Bool
    {
        return FunkinAssets.exists(path, type);
    }

    static function getTextAsset(path:String):String
    {
        var content = FunkinAssets.getContent(path);

        if (content == null) return null;

        if (path.endsWith("/Animation.json") || path == "Animation.json")
        {
            try
            {
                var data:Dynamic = haxe.Json.parse(content);

                if (data != null)
                {
                    var md:Dynamic = Reflect.field(data, "MD");

                    if (md == null)
                    {
                        md = {};
                        Reflect.setField(data, "MD", md);
                    }

                    if (Reflect.field(md, "FRT") == null)
                        Reflect.setField(md, "FRT", 24);

                    if (Reflect.field(md, "W") == null)
                        Reflect.setField(md, "W", 1280);

                    if (Reflect.field(md, "H") == null)
                        Reflect.setField(md, "H", 720);

                    if (Reflect.field(md, "BGC") == null)
                        Reflect.setField(md, "BGC", "#FFFFFF");

                    content = haxe.Json.stringify(data);
                }
            }
            catch (e:Dynamic)
            {
                trace('Could not normalize Animate atlas metadata: $path ($e)');
            }
        }

        return content;
    }

    static function getBytesAsset(path:String):haxe.io.Bytes
    {
        return FunkinAssets.getBytes(path);
    }

    static function getBitmapDataAsset(path:String):BitmapData
    {
        return cast FunkinAssets.getBitmapData(path);
    }

    static function listAssets(
        path:String,
        ?type:AssetType,
        ?library:String,
        includeSubDirectories:Bool = false
    ):Array<String>
    {
        var assets:Array<String> = [];

        #if (MODS_ALLOWED || ASSET_REDIRECT)
        if ((library == null || library.length == 0)
            && FileSystem.exists(path)
            && FileSystem.isDirectory(path))
        {
            collectFiles(path, path, includeSubDirectories, assets);
            return assets;
        }
        #end

        var prefix = path;
        if (!prefix.endsWith("/")) prefix += "/";

        var allAssets = openfl.utils.Assets.list(type);

        if (allAssets == null) return assets;

        for (asset in allAssets)
        {
            if (!asset.startsWith(prefix)) continue;

            var relative = asset.substr(prefix.length);

            if (includeSubDirectories || !relative.contains("/"))
                assets.push(relative);
        }

        return assets;
    }

    #if (MODS_ALLOWED || ASSET_REDIRECT)
    static function collectFiles(
        directory:String,
        root:String,
        recursive:Bool,
        output:Array<String>
    ):Void
    {
        for (entry in FileSystem.readDirectory(directory))
        {
            var fullPath = directory + "/" + entry;

            if (FileSystem.isDirectory(fullPath))
            {
                if (recursive)
                    collectFiles(fullPath, root, recursive, output);
            }
            else
            {
                output.push(fullPath.substr(root.length + 1));
            }
        }
    }
    #end
}
