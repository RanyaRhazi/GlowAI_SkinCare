import { Routes } from '@angular/router';
import { HomeComponent } from './home/home.component';
import { TeamComponent } from './team/team.component';
import { DemoComponent } from './pages/demo/demo.component';

export const routes: Routes = [
    { path: '', component: HomeComponent },  // The default route (empty path) will load the HomeComponent
    { path: 'team', component: TeamComponent },  // The default route (empty path) will load the HomeComponent
    {
      path: 'demo',component: DemoComponent
    },
    
  ];
