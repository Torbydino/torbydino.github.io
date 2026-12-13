#import "XXRootViewController.h"
#include <stdlib.h>

@interface XXRootViewController () <UIAlertViewDelegate>
@property (nonatomic, strong) NSArray *games;
@end

@implementation XXRootViewController

- (void)dealloc {
    [_games release];
    [super dealloc];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Tornix Store";
    self.view.backgroundColor = [UIColor whiteColor];
    [self loadCatalog];
}

- (void)loadCatalog {
    NSString *urlString = @"https://torbydino.github.io/store/catalog.plist";
    NSString *tempPath = @"/tmp/tornix_catalog.plist";

    [[NSFileManager defaultManager] removeItemAtPath:tempPath error:nil];

    NSString *cmd = [NSString stringWithFormat:@"/usr/bin/curl -fsSL \"%@\" -o \"%@\"", urlString, tempPath];
    int status = system([cmd UTF8String]);

    NSArray *loadedGames = nil;
    if (status == 0) {
        loadedGames = [NSArray arrayWithContentsOfFile:tempPath];
    }

    if (!loadedGames) {
        NSURL *url = [NSURL URLWithString:urlString];
        loadedGames = [NSArray arrayWithContentsOfURL:url];
    }

    if ([loadedGames isKindOfClass:[NSArray class]] && [loadedGames count] > 0) {
        self.games = loadedGames;
        [self.tableView reloadData];
    } else {
        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"Catalogo non disponibile"
                                                        message:@"Impossibile caricare catalog.plist. Controlla l'URL o la connessione."
                                                       delegate:nil
                                              cancelButtonTitle:@"OK"
                                              otherButtonTitles:nil];
        [alert show];
        [alert release];
    }
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return [self.games count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *CellIdentifier = @"GameCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:CellIdentifier] autorelease];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    }

    NSDictionary *game = [self.games objectAtIndex:indexPath.row];
    NSString *name = [game objectForKey:@"name"] ?: @"Gioco senza nome";
    NSString *version = [game objectForKey:@"version"] ?: @"";
    NSString *developer = [game objectForKey:@"developer"] ?: @"";

    cell.textLabel.text = version.length > 0 ? [NSString stringWithFormat:@"%@ (%@)", name, version] : name;
    cell.detailTextLabel.text = developer;

    return cell;
}

#pragma mark - Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];

    NSDictionary *game = [self.games objectAtIndex:indexPath.row];
    NSString *name = [game objectForKey:@"name"] ?: @"Gioco";
    NSString *version = [game objectForKey:@"version"] ?: @"-";
    NSString *developer = [game objectForKey:@"developer"] ?: @"-";
    NSString *description = [game objectForKey:@"description"] ?: @"Nessuna descrizione.";
    NSString *ipaURL = [game objectForKey:@"ipaURL"] ?: @"";

    NSString *message = [NSString stringWithFormat:@"Versione: %@\nSviluppatore: %@\n\n%@", version, developer, description];

    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:name
                                                    message:message
                                                   delegate:self
                                          cancelButtonTitle:@"Chiudi"
                                          otherButtonTitles:(ipaURL.length > 0 ? @"Scarica IPA" : nil), nil];
    alert.tag = indexPath.row;
    [alert show];
    [alert release];
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex == alertView.cancelButtonIndex) {
        return;
    }

    if (alertView.tag >= 0 && alertView.tag < (NSInteger)[self.games count]) {
        NSDictionary *game = [self.games objectAtIndex:alertView.tag];
        NSString *ipaURL = [game objectForKey:@"ipaURL"];
        if (ipaURL.length > 0) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:ipaURL]];
        }
    }
}

@end
