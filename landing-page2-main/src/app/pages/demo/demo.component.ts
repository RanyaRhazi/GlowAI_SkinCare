import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { HttpClient } from '@angular/common/http';

@Component({
  selector: 'app-demo',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './demo.component.html',
  styleUrls: ['./demo.component.scss']
})
export class DemoComponent {
  formData = {
    name: '',
    email: ''
  };

  loading = false;
  successMessage = '';
  errorMessage = '';

  submitted = false;
  formFadeOut = false;


  constructor(private http: HttpClient) {}

  sendFeedback() {
    this.loading = true;
    this.successMessage = '';
    this.errorMessage = '';
  
    this.http
      .post('https://api.yourglow.ai/forms/sendEmail', this.formData)
      .subscribe({
        next: () => {
          this.loading = false;
          this.formFadeOut = true;
  
          setTimeout(() => {
            this.submitted = true;
          }, 400); // matches fade-out duration
        },
        error: () => {
          this.errorMessage = '❌ Something went wrong. Please try again.';
          this.loading = false;
        }
      });
  }
  
}
