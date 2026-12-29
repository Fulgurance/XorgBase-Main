class Target < ISM::Software

    def prepare
        super

        replaceFileText(path:       "#{sourcePath}/configure",
                        text:       "OS_CFLAGS=\"-D_XOPEN_SOURCE=500\"",
                        newText:    "OS_CFLAGS=\"-D_XOPEN_SOURCE=600\"")
    end
    
    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr      \
                                 --sysconfdir=/etc   \
                                 --localstatedir=/var",
                     path: inSourceBuildPath)
    end
    
    def build
        super

        runMakeCommand(path: inSourceBuildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       inSourceBuildPath)
    end

end
